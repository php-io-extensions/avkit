#include "runtime.h"

#include <objc/runtime.h>

static zend_object_handlers avkit_handlers;

/* Objective-C class name => PHP class, for boxing an id as its nearest bound class. */
static HashTable avkit_objc_classes;

static zend_object *avkit_create_object(zend_class_entry *ce)
{
	avkit_object *intern = zend_object_alloc(sizeof(avkit_object), ce);

	zend_object_std_init(&intern->std, ce);
	object_properties_init(&intern->std, ce);
	intern->std.handlers = &avkit_handlers;

	return &intern->std;
}

static void avkit_free_object(zend_object *object)
{
	avkit_object *intern = avkit_object_from(object);

	if (intern->ptr != NULL) {
		zend_hash_index_del(&AVKIT_G(boxes), (zend_ulong) (uintptr_t) intern->ptr);

		if (intern->cf) {
			CFRelease((CFTypeRef) intern->ptr);
		} else {
			@autoreleasepool {
				[(id) intern->ptr release];
			}
		}

		intern->ptr = NULL;
	}

	zend_object_std_dtor(object);
}

void avkit_object_setup(zend_class_entry *ce)
{
	static bool handlers_ready = false;

	if (!handlers_ready) {
		memcpy(&avkit_handlers, zend_get_std_object_handlers(), sizeof(zend_object_handlers));
		avkit_handlers.offset = XtOffsetOf(avkit_object, std);
		avkit_handlers.free_obj = avkit_free_object;
		avkit_handlers.clone_obj = NULL;
		avkit_handlers.compare = zend_objects_not_comparable;
		handlers_ready = true;
	}

	ce->create_object = avkit_create_object;
	ce->default_object_handlers = &avkit_handlers;
}

void avkit_objc_classes_init(void)
{
	zend_hash_init(&avkit_objc_classes, 32, NULL, NULL, 1);
}

void avkit_objc_classes_destroy(void)
{
	zend_hash_destroy(&avkit_objc_classes);
}

void avkit_map_objc_class(const char *objc_class, zend_class_entry *ce)
{
	zend_hash_str_update_ptr(&avkit_objc_classes, objc_class, strlen(objc_class), ce);
}

/* The PHP object already standing for this native object, with a new reference. */
static bool avkit_box_existing(zval *rv, const void *ptr)
{
	zend_object *existing = zend_hash_index_find_ptr(&AVKIT_G(boxes), (zend_ulong) (uintptr_t) ptr);

	if (existing == NULL) {
		return false;
	}

	ZVAL_OBJ_COPY(rv, existing);
	return true;
}

static void avkit_box_new(zval *rv, zend_class_entry *ce, void *retained, bool cf)
{
	zend_object *object = avkit_create_object(ce);
	avkit_object *intern = avkit_object_from(object);

	intern->ptr = retained;
	intern->cf = cf;
	zend_hash_index_add_new_ptr(&AVKIT_G(boxes), (zend_ulong) (uintptr_t) retained, object);

	ZVAL_OBJ(rv, object);
}

/* The nearest bound class of obj's class chain when it is a kind of ce, else ce. */
static zend_class_entry *avkit_class_for(id obj, zend_class_entry *ce)
{
	/* An NSProxy stands for another object: map it by the class it answers. */
	Class start = [obj isProxy] ? [obj class] : object_getClass(obj);

	for (Class cls = start; cls != Nil; cls = class_getSuperclass(cls)) {
		const char *name = class_getName(cls);
		zend_class_entry *mapped = zend_hash_str_find_ptr(&avkit_objc_classes, name, strlen(name));

		if (mapped != NULL) {
			return instanceof_function(mapped, ce) ? mapped : ce;
		}
	}

	return ce;
}

void avkit_box_objc(zval *rv, id obj, zend_class_entry *ce)
{
	if (obj == nil) {
		ZVAL_NULL(rv);
		return;
	}

	if (avkit_box_existing(rv, (const void *) obj)) {
		return;
	}

	avkit_box_new(rv, avkit_class_for(obj, ce), (void *) [obj retain], false);
}

void avkit_box_objc_owned(zval *rv, id obj, zend_class_entry *ce)
{
	if (obj == nil) {
		ZVAL_NULL(rv);
		return;
	}

	if (avkit_box_existing(rv, (const void *) obj)) {
		@autoreleasepool {
			[obj release];
		}
		return;
	}

	avkit_box_new(rv, avkit_class_for(obj, ce), (void *) obj, false);
}

void avkit_box_cf(zval *rv, CFTypeRef ref, zend_class_entry *ce)
{
	if (ref == NULL) {
		ZVAL_NULL(rv);
		return;
	}

	if (avkit_box_existing(rv, ref)) {
		return;
	}

	avkit_box_new(rv, ce, (void *) CFRetain(ref), true);
}

Class avkit_called_class(zend_execute_data *execute_data)
{
	for (zend_class_entry *ce = zend_get_called_scope(execute_data); ce != NULL; ce = ce->parent) {
		Class cls = objc_getClass(ZSTR_VAL(ce->name));

		if (cls != Nil) {
			return cls;
		}
	}

	return Nil;
}

void avkit_pointer(INTERNAL_FUNCTION_PARAMETERS)
{
	ZEND_PARSE_PARAMETERS_NONE();

	RETURN_LONG((zend_long) (uintptr_t) avkit_object_from(Z_OBJ_P(ZEND_THIS))->ptr);
}

void avkit_from_pointer(INTERNAL_FUNCTION_PARAMETERS)
{
	zend_long pointer;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_LONG(pointer)
	ZEND_PARSE_PARAMETERS_END();

	zend_class_entry *ce = zend_get_called_scope(execute_data);
	void *ptr = (void *) (uintptr_t) pointer;

	/* The address is trusted to hold the called class's native object; 0 is NULL, which boxes as null. */
	AVKIT_BEGIN
		if (instanceof_function(ce, avkit_ce_CVBuffer)) {
			if (ce == avkit_ce_CVPixelBuffer) {
				avkit_box_cf(return_value, ptr, ce);
			} else {
				avkit_box_image_buffer(return_value, (CVImageBufferRef) ptr);
			}
		} else if (instanceof_function(ce, avkit_ce_CMFormatDescription)) {
			if (ce == avkit_ce_CMFormatDescription) {
				avkit_box_format_description(return_value, (CMFormatDescriptionRef) ptr);
			} else {
				avkit_box_cf(return_value, ptr, ce);
			}
		} else if (ce == avkit_ce_CMSampleBuffer || ce == avkit_ce_CMBlockBuffer) {
			avkit_box_cf(return_value, ptr, ce);
		} else {
			avkit_box_objc(return_value, (id) ptr, ce);
		}
	AVKIT_END
}

NSString *avkit_nsstring(zend_string *str)
{
	return [[[NSString alloc] initWithBytes:ZSTR_VAL(str) length:ZSTR_LEN(str) encoding:NSUTF8StringEncoding] autorelease];
}

zend_string *avkit_zend_string(CFStringRef str)
{
	CFIndex length = CFStringGetLength(str);
	CFIndex max = CFStringGetMaximumSizeForEncoding(length, kCFStringEncodingUTF8);
	zend_string *out = zend_string_alloc(max, 0);
	CFIndex used = 0;

	CFStringGetBytes(str, CFRangeMake(0, length), kCFStringEncodingUTF8, '?', false, (UInt8 *) ZSTR_VAL(out), max, &used);
	ZSTR_VAL(out)[used] = '\0';
	ZSTR_LEN(out) = used;

	return out;
}

const char *avkit_cfstring_constant(CFStringRef str)
{
	static char buffer[256];

	if (!CFStringGetCString(str, buffer, sizeof(buffer), kCFStringEncodingUTF8)) {
		buffer[0] = '\0';
	}

	return buffer;
}

zend_long avkit_enum_value(zend_object *case_obj)
{
	return Z_LVAL_P(zend_enum_fetch_case_value(case_obj));
}

void avkit_return_enum(zval *rv, zend_class_entry *ce, zend_long value, bool int_fallback)
{
	zend_object *case_obj = NULL;

	/* With try set, Zend answers a value no case has with SUCCESS and no case: that is the fallback. */
	if (zend_enum_get_case_by_value(&case_obj, ce, value, NULL, int_fallback) == SUCCESS && case_obj != NULL) {
		ZVAL_OBJ_COPY(rv, case_obj);
		return;
	}

	if (int_fallback) {
		ZVAL_LONG(rv, value);
		return;
	}

	ZVAL_NULL(rv);
}

NSDictionary *avkit_nsdictionary(HashTable *ht, uint32_t arg_num)
{
	NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithCapacity:zend_hash_num_elements(ht)];
	zend_string *key;
	zval *value;

	ZEND_HASH_FOREACH_STR_KEY_VAL(ht, key, value) {
		id object = nil;

		if (key == NULL) {
			zend_argument_value_error(arg_num, "must have string keys only");
			return nil;
		}

		ZVAL_DEREF(value);
		switch (Z_TYPE_P(value)) {
			case IS_STRING: object = avkit_nsstring(Z_STR_P(value)); break;
			case IS_LONG:   object = [NSNumber numberWithLongLong:(long long) Z_LVAL_P(value)]; break;
			case IS_DOUBLE: object = [NSNumber numberWithDouble:Z_DVAL_P(value)]; break;
			case IS_TRUE:   object = [NSNumber numberWithBool:YES]; break;
			case IS_FALSE:  object = [NSNumber numberWithBool:NO]; break;
			case IS_OBJECT:
				if (Z_OBJ_HT_P(value) == &avkit_handlers) {
					object = AVKIT_ID(Z_OBJ_P(value));
				}
				break;
		}

		if (object == nil) {
			zend_argument_type_error(arg_num, "value for key \"%s\" must be string, int, float, bool or an avkit object, %s given",
				ZSTR_VAL(key), zend_zval_value_name(value));
			return nil;
		}

		dict[avkit_nsstring(key)] = object;
	} ZEND_HASH_FOREACH_END();

	return dict;
}

NSURL *avkit_url_from(zend_string *url, uint32_t arg_num)
{
	NSString *string = avkit_nsstring(url);
	NSURL *made = string != nil ? [NSURL URLWithString:string] : nil;

	if (made == nil) {
		zend_argument_value_error(arg_num, "must be a URL NSURL can read");
		return nil;
	}

	return made;
}

bool avkit_rect_from(HashTable *array, uint32_t arg_num, NSRect *out)
{
	double v[4];

	if (zend_hash_num_elements(array) != 4) {
		zend_argument_value_error(arg_num, "must be [x, y, width, height]");
		return false;
	}

	for (zend_ulong i = 0; i < 4; i++) {
		zval *value = zend_hash_index_find(array, i);

		if (value == NULL || (Z_TYPE_P(value) != IS_LONG && Z_TYPE_P(value) != IS_DOUBLE)) {
			zend_argument_value_error(arg_num, "must be [x, y, width, height]");
			return false;
		}
		v[i] = zval_get_double(value);
	}

	*out = NSMakeRect(v[0], v[1], v[2], v[3]);
	return true;
}

void avkit_size_new(zval *rv, CGSize size)
{
	array_init_size(rv, 2);
	add_next_index_double(rv, size.width);
	add_next_index_double(rv, size.height);
}

/* The NSError is copied into an array, not handed out by address: AVFoundation's errors are autoreleased, so an address would outlive the object. */
void avkit_nserror_new(zval *rv, NSError *error)
{
	if (error == nil) {
		ZVAL_NULL(rv);
		return;
	}

	array_init_size(rv, 3);
	add_assoc_string(rv, "domain", (char *) ([[error domain] UTF8String] ?: ""));
	add_assoc_long(rv, "code", (zend_long) [error code]);
	add_assoc_string(rv, "localizedDescription", (char *) ([[error localizedDescription] UTF8String] ?: ""));
}

void avkit_nserror_out(zval *ref, NSError *error)
{
	if (ref == NULL) {
		return;
	}

	zval value;

	avkit_nserror_new(&value, error);
	ZEND_TRY_ASSIGN_REF_TMP(ref, &value);
}

void avkit_throw_nsexception(NSException *exception)
{
	if (EG(exception) != NULL) {
		return;
	}

	zend_throw_exception_ex(avkit_ce_AVKitException, 0, "%s: %s",
		[[exception name] UTF8String] ?: "NSException",
		[[exception reason] UTF8String] ?: "(no reason)");
}

#ifdef AVKIT_PROBES
bool avkit_probe_off(const char *id)
{
	const char *off = getenv("AVKIT_PROBE_OFF");

	return off != NULL && strcmp(off, id) == 0;
}
#endif

/*
 * avkit's own object model: one PHP object per native object, retained while PHP holds it,
 * boxed as the nearest bound class of its Objective-C class chain (an AVURLAsset an AVAsset
 * method answers is an AVURLAsset). An NSException becomes AVKitException. No other
 * extension's classes or headers are used: an NSURL crosses as its string, an NSError as
 * ['domain', 'code', 'localizedDescription'], a CGSize as [width, height], an NSRect as
 * [x, y, width, height], and any object another extension holds as its address (pointer()).
 */

#ifndef AVKIT_RUNTIME_H
#define AVKIT_RUNTIME_H

#ifdef HAVE_CONFIG_H
# include "config.h"
#endif

#include <stddef.h>
#include "php.h"
#include "zend_enum.h"
#include "zend_exceptions.h"
#include "php_avkit.h"

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKit.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>

ZEND_BEGIN_MODULE_GLOBALS(avkit)
	HashTable boxes;               /* native address => zend_object*, not refcounted */
ZEND_END_MODULE_GLOBALS(avkit)

ZEND_EXTERN_MODULE_GLOBALS(avkit)
#define AVKIT_G(v) ZEND_MODULE_GLOBALS_ACCESSOR(avkit, v)

typedef struct {
	void *ptr;                     /* retained id or CFTypeRef, NULL before boxing */
	bool cf;                       /* CFRelease() on free instead of -release */
	zend_object std;
} avkit_object;

static zend_always_inline avkit_object *avkit_object_from(zend_object *obj)
{
	return (avkit_object *) ((char *) obj - offsetof(avkit_object, std));
}

#define AVKIT_ID(zobj) ((id) avkit_object_from(zobj)->ptr)
#define AVKIT_CF(zobj) ((CFTypeRef) avkit_object_from(zobj)->ptr)

extern zend_class_entry *avkit_ce_AVKitException;
extern zend_class_entry *avkit_ce_CMTime;
extern zend_class_entry *avkit_ce_AVPlayerItemStatus;
extern zend_class_entry *avkit_ce_AVPlayerItem;
extern zend_class_entry *avkit_ce_AVPlayerItemOutput;
extern zend_class_entry *avkit_ce_AVPlayerItemVideoOutput;
extern zend_class_entry *avkit_ce_AVPlayerTimeControlStatus;
extern zend_class_entry *avkit_ce_AVPlayerActionAtItemEnd;
extern zend_class_entry *avkit_ce_AVPlayer;
extern zend_class_entry *avkit_ce_AVPlayerViewControlsStyle;
extern zend_class_entry *avkit_ce_AVPlayerView;

extern zend_class_entry *avkit_ce_CMTimeRange;
extern zend_class_entry *avkit_ce_CMVideoDimensions;
extern zend_class_entry *avkit_ce_AudioStreamBasicDescription;
extern zend_class_entry *avkit_ce_CMSampleBuffer;
extern zend_class_entry *avkit_ce_CMBlockBuffer;
extern zend_class_entry *avkit_ce_CMFormatDescription;
extern zend_class_entry *avkit_ce_CMVideoFormatDescription;
extern zend_class_entry *avkit_ce_CMAudioFormatDescription;
extern zend_class_entry *avkit_ce_CVBuffer;
extern zend_class_entry *avkit_ce_CVImageBuffer;
extern zend_class_entry *avkit_ce_CVPixelBuffer;
extern zend_class_entry *avkit_ce_AVAsset;
extern zend_class_entry *avkit_ce_AVURLAsset;
extern zend_class_entry *avkit_ce_AVAssetTrack;
extern zend_class_entry *avkit_ce_AVAssetReaderStatus;
extern zend_class_entry *avkit_ce_AVAssetReaderOutput;
extern zend_class_entry *avkit_ce_AVAssetReaderTrackOutput;
extern zend_class_entry *avkit_ce_AVAssetReader;

void avkit_register_CoreVideo(int module_number);
void avkit_register_CoreMedia(int module_number);
void avkit_register_AVFoundation(int module_number);
void avkit_register_AVFAudio(int module_number);
void avkit_register_AVKit(int module_number);

/* Object model. */
void avkit_object_setup(zend_class_entry *ce);
void avkit_objc_classes_init(void);
void avkit_objc_classes_destroy(void);
void avkit_map_objc_class(const char *objc_class, zend_class_entry *ce);
/* Boxes obj as the nearest bound class of its class chain that is a kind of ce, else as ce; the PHP object already holding obj when there is one. nil → null. */
void avkit_box_objc(zval *rv, id obj, zend_class_entry *ce);
/* The same for a +1 object (alloc/init), without a second retain. */
void avkit_box_objc_owned(zval *rv, id obj, zend_class_entry *ce);
/* Boxes a CF object as ce, retained. NULL → null. */
void avkit_box_cf(zval *rv, CFTypeRef ref, zend_class_entry *ce);
/* The native class a static constructor was called on: the PHP class name, else the nearest parent naming one. */
Class avkit_called_class(zend_execute_data *execute_data);
/* pointer() of any avkit handle; fromPointer() boxes a trusted address as the called class (CF or Objective-C by that class). */
void avkit_pointer(INTERNAL_FUNCTION_PARAMETERS);
void avkit_from_pointer(INTERNAL_FUNCTION_PARAMETERS);

/* Values. */
NSString *avkit_nsstring(zend_string *str);
zend_string *avkit_zend_string(CFStringRef str);
/* For MINIT constant registration: the result is copied straight away. */
const char *avkit_cfstring_constant(CFStringRef str);
zend_long avkit_enum_value(zend_object *case_obj);
void avkit_return_enum(zval *rv, zend_class_entry *ce, zend_long value, bool int_fallback);
/* A PHP array as an NSDictionary: string keys; string, int, float, bool or avkit object values. Autoreleased; nil with an error. */
NSDictionary *avkit_nsdictionary(HashTable *ht, uint32_t arg_num);
/* The NSURL of a URL string; nil with a ValueError when NSURL cannot read it. Autoreleased. */
NSURL *avkit_url_from(zend_string *url, uint32_t arg_num);
/* [x, y, width, height] → NSRect; anything else is a ValueError naming arg_num (false). */
bool avkit_rect_from(HashTable *array, uint32_t arg_num, NSRect *out);
/* A CGSize as [width, height]. */
void avkit_size_new(zval *rv, CGSize size);
/* An NSError as ['domain', 'code', 'localizedDescription']; nil → null. */
void avkit_nserror_new(zval *rv, NSError *error);
/* Writes the NSError an NSError** received into the by-reference PHP parameter, when one was given. */
void avkit_nserror_out(zval *ref, NSError *error);
void avkit_throw_nsexception(NSException *exception);

/* CMTime value class: properties 0 = value, 1 = timescale, 2 = flags, 3 = epoch, as the struct. */
bool avkit_cmtime_from(zend_object *time, uint32_t arg_num, CMTime *out);
void avkit_cmtime_new(zval *rv, CMTime time);

/* CMTimeRange value class: properties 0 = start, 1 = duration, CMTime objects. */
bool avkit_cmtimerange_from(zend_object *range, uint32_t arg_num, CMTimeRange *out);
void avkit_cmtimerange_new(zval *rv, CMTimeRange range);

/* A CMFormatDescription boxed as CMVideoFormatDescription or CMAudioFormatDescription by its media type. */
void avkit_box_format_description(zval *rv, CMFormatDescriptionRef desc);
/* A CVImageBuffer boxed as CVPixelBuffer when it is one. */
void avkit_box_image_buffer(zval *rv, CVImageBufferRef buffer);

/*
 * The probe switch. A kept refusal site reads `if (!AVKIT_PROBE_OFF("<id>") && (<check>))`.
 * A build configured with --enable-avkit-probes lets env AVKIT_PROBE_OFF=<id> turn that one
 * site off, so tests/Probes can show the crash the site prevents; any other build compiles
 * the switch out.
 */
#ifdef AVKIT_PROBES
bool avkit_probe_off(const char *id);
# define AVKIT_PROBE_OFF(id) avkit_probe_off(id)
#else
# define AVKIT_PROBE_OFF(id) 0
#endif

/*
 * Every binding body runs inside an autorelease pool and turns an NSException into
 * AVKitException. RETURN_* inside the body is fine: the pool drains on the way out and
 * anything returned was boxed (retained) first.
 */
#define AVKIT_BEGIN @autoreleasepool { @try {
#define AVKIT_END } @catch (NSException *avkit_exception) { avkit_throw_nsexception(avkit_exception); RETURN_THROWS(); } }

/* Registers an Objective-C class, a root or on its avkit parent, and lets the boxing find it by name. */
#define AVKIT_ROOT(name) \
	avkit_ce_##name = register_class_##name(); \
	avkit_object_setup(avkit_ce_##name); \
	avkit_map_objc_class(#name, avkit_ce_##name)
#define AVKIT_MAP(name, parent) \
	avkit_ce_##name = register_class_##name(parent); \
	avkit_object_setup(avkit_ce_##name); \
	avkit_map_objc_class(#name, avkit_ce_##name)

/* Registers a CF type's class, a root or on its avkit parent; avkit_box_cf boxes it. */
#define AVKIT_CF_CLASS_ROOT(name) \
	avkit_ce_##name = register_class_##name(); \
	avkit_object_setup(avkit_ce_##name)
#define AVKIT_CF_CLASS(name, parent) \
	avkit_ce_##name = register_class_##name(parent); \
	avkit_object_setup(avkit_ce_##name)

/* The private constructor, pointer() and fromPointer() of a root handle class; subclasses inherit them. */
#define AVKIT_HANDLE_METHODS(cls) \
	ZEND_METHOD(cls, __construct) { ZEND_PARSE_PARAMETERS_NONE(); } \
	ZEND_METHOD(cls, pointer) { avkit_pointer(INTERNAL_FUNCTION_PARAM_PASSTHRU); } \
	ZEND_METHOD(cls, fromPointer) { avkit_from_pointer(INTERNAL_FUNCTION_PARAM_PASSTHRU); }

#define SELF(T) ((T *) AVKIT_ID(Z_OBJ_P(ZEND_THIS)))
#define OPTIONAL_ID(zobj) ((zobj) != NULL ? AVKIT_ID(zobj) : nil)
/* The class a static constructor was called on, so a subclass gets an instance of itself. */
#define CALLED ((id) avkit_called_class(execute_data))
#define CALLED_CE zend_get_called_scope(execute_data)

#define PARSE_NONE ZEND_PARSE_PARAMETERS_NONE();
#define PARSE_BOOL bool v; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_BOOL(v) ZEND_PARSE_PARAMETERS_END();
#define PARSE_DOUBLE double v; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_DOUBLE(v) ZEND_PARSE_PARAMETERS_END();
#define PARSE_LONG zend_long v; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_LONG(v) ZEND_PARSE_PARAMETERS_END();
#define PARSE_STR zend_string *v; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_STR(v) ZEND_PARSE_PARAMETERS_END();
#define PARSE_OBJ(ce) zend_object *v; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_OBJ_OF_CLASS(v, ce) ZEND_PARSE_PARAMETERS_END();
#define PARSE_OBJ_OR_NULL(ce) zend_object *v = NULL; ZEND_PARSE_PARAMETERS_START(1, 1) Z_PARAM_OBJ_OF_CLASS_OR_NULL(v, ce) ZEND_PARSE_PARAMETERS_END();

/*
 * One line per native accessor: parse, then the body inside the exception guard. No
 * main-thread gate: AVFoundation, AVFAudio and AVPlayerView's own calls run on the thread
 * they are called from.
 */
#define ANY_METHOD(cls, name, parse, body) \
ZEND_METHOD(cls, name) { parse AVKIT_BEGIN body AVKIT_END }

#define ANY_VOID_METHOD(cls, T, name, sel)                ANY_METHOD(cls, name, PARSE_NONE, [SELF(T) sel];)
#define ANY_BOOL_GET(cls, T, name, sel)                   ANY_METHOD(cls, name, PARSE_NONE, RETURN_BOOL([SELF(T) sel]);)
#define ANY_BOOL_SET(cls, T, name, sel)                   ANY_METHOD(cls, name, PARSE_BOOL, [SELF(T) sel:v];)
#define ANY_DOUBLE_GET(cls, T, name, sel)                 ANY_METHOD(cls, name, PARSE_NONE, RETURN_DOUBLE([SELF(T) sel]);)
#define ANY_LONG_GET(cls, T, name, sel)                   ANY_METHOD(cls, name, PARSE_NONE, RETURN_LONG((zend_long) [SELF(T) sel]);)
#define ANY_LONG_SET(cls, T, name, sel, NT)               ANY_METHOD(cls, name, PARSE_LONG, [SELF(T) sel:(NT) v];)
#define ANY_STR_GET(cls, T, name, sel)                    ANY_METHOD(cls, name, PARSE_NONE, RETURN_STR(avkit_zend_string((CFStringRef) [SELF(T) sel]));)
#define ANY_OBJ_GET(cls, T, name, sel, rce)               ANY_METHOD(cls, name, PARSE_NONE, avkit_box_objc(return_value, [SELF(T) sel], rce);)
#define ANY_OBJ_SET(cls, T, name, sel, ce, OT)            ANY_METHOD(cls, name, PARSE_OBJ(ce), [SELF(T) sel:(OT) AVKIT_ID(v)];)
#define ANY_OBJ_SET_OR_NULL(cls, T, name, sel, ce, OT)    ANY_METHOD(cls, name, PARSE_OBJ_OR_NULL(ce), [SELF(T) sel:(OT) OPTIONAL_ID(v)];)
#define ANY_ENUM_GET(cls, T, name, sel, ce, fallback)     ANY_METHOD(cls, name, PARSE_NONE, avkit_return_enum(return_value, ce, (zend_long) [SELF(T) sel], fallback);)
#define ANY_ENUM_SET(cls, T, name, sel, ce, ET)           ANY_METHOD(cls, name, PARSE_OBJ(ce), [SELF(T) sel:(ET) avkit_enum_value(v)];)
#define ANY_SIZE_GET(cls, T, name, sel)                   ANY_METHOD(cls, name, PARSE_NONE, avkit_size_new(return_value, [SELF(T) sel]);)

#endif

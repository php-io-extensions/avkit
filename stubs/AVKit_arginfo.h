/* This is a generated file, edit the .stub.php file instead.
 * Stub hash: 830063114264997f0c445798c64b6f817ed24d15 */

ZEND_BEGIN_ARG_INFO_EX(arginfo_class_AVPlayerView___construct, 0, 0, 0)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_class_AVPlayerView_pointer, 0, 0, IS_LONG, 0)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_class_AVPlayerView_fromPointer, 0, 1, IS_STATIC, 1)
	ZEND_ARG_TYPE_INFO(0, pointer, IS_LONG, 0)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_class_AVPlayerView_initWithFrame, 0, 1, IS_STATIC, 0)
	ZEND_ARG_TYPE_INFO(0, frameRect, IS_ARRAY, 0)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_OBJ_INFO_EX(arginfo_class_AVPlayerView_player, 0, 0, AVPlayer, 1)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_class_AVPlayerView_setPlayer, 0, 1, IS_VOID, 0)
	ZEND_ARG_OBJ_INFO(0, player, AVPlayer, 1)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_OBJ_INFO_EX(arginfo_class_AVPlayerView_controlsStyle, 0, 0, AVPlayerViewControlsStyle, 0)
ZEND_END_ARG_INFO()

ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_class_AVPlayerView_setControlsStyle, 0, 1, IS_VOID, 0)
	ZEND_ARG_OBJ_INFO(0, controlsStyle, AVPlayerViewControlsStyle, 0)
ZEND_END_ARG_INFO()

ZEND_METHOD(AVPlayerView, __construct);
ZEND_METHOD(AVPlayerView, pointer);
ZEND_METHOD(AVPlayerView, fromPointer);
ZEND_METHOD(AVPlayerView, initWithFrame);
ZEND_METHOD(AVPlayerView, player);
ZEND_METHOD(AVPlayerView, setPlayer);
ZEND_METHOD(AVPlayerView, controlsStyle);
ZEND_METHOD(AVPlayerView, setControlsStyle);

static const zend_function_entry class_AVPlayerView_methods[] = {
	ZEND_ME(AVPlayerView, __construct, arginfo_class_AVPlayerView___construct, ZEND_ACC_PRIVATE)
	ZEND_ME(AVPlayerView, pointer, arginfo_class_AVPlayerView_pointer, ZEND_ACC_PUBLIC)
	ZEND_ME(AVPlayerView, fromPointer, arginfo_class_AVPlayerView_fromPointer, ZEND_ACC_PUBLIC|ZEND_ACC_STATIC)
	ZEND_ME(AVPlayerView, initWithFrame, arginfo_class_AVPlayerView_initWithFrame, ZEND_ACC_PUBLIC|ZEND_ACC_STATIC)
	ZEND_ME(AVPlayerView, player, arginfo_class_AVPlayerView_player, ZEND_ACC_PUBLIC)
	ZEND_ME(AVPlayerView, setPlayer, arginfo_class_AVPlayerView_setPlayer, ZEND_ACC_PUBLIC)
	ZEND_ME(AVPlayerView, controlsStyle, arginfo_class_AVPlayerView_controlsStyle, ZEND_ACC_PUBLIC)
	ZEND_ME(AVPlayerView, setControlsStyle, arginfo_class_AVPlayerView_setControlsStyle, ZEND_ACC_PUBLIC)
	ZEND_FE_END
};

static zend_class_entry *register_class_AVKitException(zend_class_entry *class_entry_Exception)
{
	zend_class_entry ce, *class_entry;

	INIT_CLASS_ENTRY(ce, "AVKitException", NULL);
	class_entry = zend_register_internal_class_with_flags(&ce, class_entry_Exception, ZEND_ACC_FINAL);

	return class_entry;
}

static zend_class_entry *register_class_AVPlayerViewControlsStyle(void)
{
	zend_class_entry *class_entry = zend_register_internal_enum("AVPlayerViewControlsStyle", IS_LONG, NULL);

	zval enum_case_NONE_value;
	ZVAL_LONG(&enum_case_NONE_value, 0);
	zend_enum_add_case_cstr(class_entry, "NONE", &enum_case_NONE_value);

	zval enum_case_INLINE_value;
	ZVAL_LONG(&enum_case_INLINE_value, 1);
	zend_enum_add_case_cstr(class_entry, "INLINE", &enum_case_INLINE_value);

	zval enum_case_FLOATING_value;
	ZVAL_LONG(&enum_case_FLOATING_value, 2);
	zend_enum_add_case_cstr(class_entry, "FLOATING", &enum_case_FLOATING_value);

	zval enum_case_MINIMAL_value;
	ZVAL_LONG(&enum_case_MINIMAL_value, 3);
	zend_enum_add_case_cstr(class_entry, "MINIMAL", &enum_case_MINIMAL_value);

	return class_entry;
}

static zend_class_entry *register_class_AVPlayerView(void)
{
	zend_class_entry ce, *class_entry;

	INIT_CLASS_ENTRY(ce, "AVPlayerView", class_AVPlayerView_methods);
	class_entry = zend_register_internal_class_with_flags(&ce, NULL, ZEND_ACC_NOT_SERIALIZABLE);

	return class_entry;
}

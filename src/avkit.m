#include "runtime.h"
#include "ext/standard/info.h"

ZEND_DECLARE_MODULE_GLOBALS(avkit)

static PHP_GINIT_FUNCTION(avkit)
{
#if defined(COMPILE_DL_AVKIT) && defined(ZTS)
	ZEND_TSRMLS_CACHE_UPDATE();
#endif
	zend_hash_init(&avkit_globals->boxes, 64, NULL, NULL, 1);
}

static PHP_GSHUTDOWN_FUNCTION(avkit)
{
	zend_hash_destroy(&avkit_globals->boxes);
}

PHP_MINIT_FUNCTION(avkit)
{
#ifdef AVKIT_PROBES
	REGISTER_BOOL_CONSTANT("AVKIT_PROBES", true, CONST_PERSISTENT);
#endif
	avkit_objc_classes_init();
	avkit_register_CoreVideo(module_number);
	avkit_register_CoreMedia(module_number);
	avkit_register_AVFoundation(module_number);
	avkit_register_AVFAudio(module_number);
	avkit_register_AVKit(module_number);
	return SUCCESS;
}

PHP_MSHUTDOWN_FUNCTION(avkit)
{
	avkit_objc_classes_destroy();
	return SUCCESS;
}

PHP_RINIT_FUNCTION(avkit)
{
#if defined(COMPILE_DL_AVKIT) && defined(ZTS)
	ZEND_TSRMLS_CACHE_UPDATE();
#endif
	return SUCCESS;
}

PHP_MINFO_FUNCTION(avkit)
{
	php_info_print_table_start();
	php_info_print_table_header(2, "avkit support", "enabled");
	php_info_print_table_row(2, "Version", PHP_AVKIT_VERSION);
	php_info_print_table_end();
}

zend_module_entry avkit_module_entry = {
	STANDARD_MODULE_HEADER_EX,
	NULL,
	NULL,
	"avkit",
	NULL,
	PHP_MINIT(avkit),
	PHP_MSHUTDOWN(avkit),
	PHP_RINIT(avkit),
	NULL,
	PHP_MINFO(avkit),
	PHP_AVKIT_VERSION,
	PHP_MODULE_GLOBALS(avkit),
	PHP_GINIT(avkit),
	PHP_GSHUTDOWN(avkit),
	NULL,
	STANDARD_MODULE_PROPERTIES_EX
};

#ifdef COMPILE_DL_AVKIT
# ifdef ZTS
ZEND_TSRMLS_CACHE_DEFINE()
# endif
ZEND_GET_MODULE(avkit)
#endif

#include "runtime.h"
#include "../stubs/AVKit_arginfo.h"

_Static_assert(AVPlayerViewControlsStyleNone == 0 && AVPlayerViewControlsStyleInline == 1 && AVPlayerViewControlsStyleFloating == 2
	&& AVPlayerViewControlsStyleMinimal == 3 && AVPlayerViewControlsStyleDefault == 1, "AVPlayerViewControlsStyle values moved");

zend_class_entry *avkit_ce_AVKitException;
zend_class_entry *avkit_ce_AVPlayerViewControlsStyle;
zend_class_entry *avkit_ce_AVPlayerView;

void avkit_register_AVKit(int module_number)
{
	avkit_ce_AVKitException = register_class_AVKitException(zend_ce_exception);
	avkit_ce_AVPlayerViewControlsStyle = register_class_AVPlayerViewControlsStyle();
	AVKIT_ROOT(AVPlayerView);
}

AVKIT_HANDLE_METHODS(AVPlayerView)

ZEND_METHOD(AVPlayerView, initWithFrame)
{
	HashTable *frame;
	NSRect rect;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_ARRAY_HT(frame)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_rect_from(frame, 1, &rect)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		AVPlayerView *made = [[CALLED alloc] initWithFrame:rect];
		avkit_box_objc_owned(return_value, made, CALLED_CE);
	AVKIT_END
}
ANY_OBJ_GET(AVPlayerView, AVPlayerView, player, player, avkit_ce_AVPlayer)
ANY_OBJ_SET_OR_NULL(AVPlayerView, AVPlayerView, setPlayer, setPlayer, avkit_ce_AVPlayer, AVPlayer *)
ANY_ENUM_GET(AVPlayerView, AVPlayerView, controlsStyle, controlsStyle, avkit_ce_AVPlayerViewControlsStyle, false)
ANY_ENUM_SET(AVPlayerView, AVPlayerView, setControlsStyle, setControlsStyle, avkit_ce_AVPlayerViewControlsStyle, AVPlayerViewControlsStyle)

#include "runtime.h"
#include "../stubs/AVFoundation_arginfo.h"

_Static_assert(AVPlayerItemStatusUnknown == 0 && AVPlayerItemStatusReadyToPlay == 1 && AVPlayerItemStatusFailed == 2, "AVPlayerItemStatus values moved");
_Static_assert(AVPlayerTimeControlStatusPaused == 0 && AVPlayerTimeControlStatusWaitingToPlayAtSpecifiedRate == 1 && AVPlayerTimeControlStatusPlaying == 2, "AVPlayerTimeControlStatus values moved");
_Static_assert(AVPlayerActionAtItemEndAdvance == 0 && AVPlayerActionAtItemEndPause == 1 && AVPlayerActionAtItemEndNone == 2, "AVPlayerActionAtItemEnd values moved");

zend_class_entry *avkit_ce_AVPlayerItemStatus;
zend_class_entry *avkit_ce_AVPlayerItem;
zend_class_entry *avkit_ce_AVPlayerItemOutput;
zend_class_entry *avkit_ce_AVPlayerItemVideoOutput;
zend_class_entry *avkit_ce_AVPlayerTimeControlStatus;
zend_class_entry *avkit_ce_AVPlayerActionAtItemEnd;
zend_class_entry *avkit_ce_AVPlayer;

void avkit_register_AVFoundation(int module_number)
{
	register_AVFoundation_symbols(module_number);

	avkit_ce_AVPlayerItemStatus = register_class_AVPlayerItemStatus();
	avkit_ce_AVPlayerTimeControlStatus = register_class_AVPlayerTimeControlStatus();
	avkit_ce_AVPlayerActionAtItemEnd = register_class_AVPlayerActionAtItemEnd();

	AVKIT_ROOT(AVPlayerItem);
	AVKIT_ROOT(AVPlayerItemOutput);
	AVKIT_MAP(AVPlayerItemVideoOutput, avkit_ce_AVPlayerItemOutput);
	AVKIT_ROOT(AVPlayer);

	avkit_ce_AVAssetReaderStatus = register_class_AVAssetReaderStatus();
	AVKIT_ROOT(AVAsset);
	AVKIT_MAP(AVURLAsset, avkit_ce_AVAsset);
	AVKIT_ROOT(AVAssetTrack);
	AVKIT_ROOT(AVAssetReaderOutput);
	AVKIT_MAP(AVAssetReaderTrackOutput, avkit_ce_AVAssetReaderOutput);
	AVKIT_ROOT(AVAssetReader);
}

_Static_assert(AVAssetReaderStatusUnknown == 0 && AVAssetReaderStatusReading == 1 && AVAssetReaderStatusCompleted == 2
	&& AVAssetReaderStatusFailed == 3 && AVAssetReaderStatusCancelled == 4, "AVAssetReaderStatus values moved");

zend_class_entry *avkit_ce_AVAsset;
zend_class_entry *avkit_ce_AVURLAsset;
zend_class_entry *avkit_ce_AVAssetTrack;
zend_class_entry *avkit_ce_AVAssetReaderStatus;
zend_class_entry *avkit_ce_AVAssetReaderOutput;
zend_class_entry *avkit_ce_AVAssetReaderTrackOutput;
zend_class_entry *avkit_ce_AVAssetReader;

AVKIT_HANDLE_METHODS(AVAsset)
AVKIT_HANDLE_METHODS(AVAssetTrack)
AVKIT_HANDLE_METHODS(AVAssetReaderOutput)
AVKIT_HANDLE_METHODS(AVAssetReader)
AVKIT_HANDLE_METHODS(AVPlayerItem)
AVKIT_HANDLE_METHODS(AVPlayerItemOutput)
AVKIT_HANDLE_METHODS(AVPlayer)

static void avkit_return_objects(zval *rv, NSArray *objects, zend_class_entry *ce)
{
	array_init(rv);
	for (id object in objects) {
		zval boxed;
		avkit_box_objc(&boxed, object, ce);
		add_next_index_zval(rv, &boxed);
	}
}

/* AVAsset */
ANY_METHOD(AVAsset, duration, PARSE_NONE, avkit_cmtime_new(return_value, [SELF(AVAsset) duration]);)
ANY_METHOD(AVAsset, tracks, PARSE_NONE, avkit_return_objects(return_value, [SELF(AVAsset) tracks], avkit_ce_AVAssetTrack);)
ANY_METHOD(AVAsset, tracksWithMediaType, PARSE_STR, avkit_return_objects(return_value, [SELF(AVAsset) tracksWithMediaType:avkit_nsstring(v)], avkit_ce_AVAssetTrack);)

/* AVURLAsset */
ZEND_METHOD(AVURLAsset, URLAssetWithURLOptions)
{
	zend_string *url;
	HashTable *options = NULL;

	ZEND_PARSE_PARAMETERS_START(2, 2)
		Z_PARAM_STR(url)
		Z_PARAM_ARRAY_HT_OR_NULL(options)
	ZEND_PARSE_PARAMETERS_END();

	AVKIT_BEGIN
		NSURL *made = avkit_url_from(url, 1);
		NSDictionary *dictionary = nil;

		if (made == nil) {
			RETURN_THROWS();
		}
		if (options != NULL && (dictionary = avkit_nsdictionary(options, 2)) == nil) {
			RETURN_THROWS();
		}
		avkit_box_objc(return_value, [CALLED URLAssetWithURL:made options:dictionary], CALLED_CE);
	AVKIT_END
}
ANY_METHOD(AVURLAsset, URL, PARSE_NONE, RETURN_STR(avkit_zend_string((CFStringRef) [[SELF(AVURLAsset) URL] absoluteString]));)

/* AVAssetTrack */
ANY_LONG_GET(AVAssetTrack, AVAssetTrack, trackID, trackID)
ANY_STR_GET(AVAssetTrack, AVAssetTrack, mediaType, mediaType)
ANY_SIZE_GET(AVAssetTrack, AVAssetTrack, naturalSize, naturalSize)
ANY_DOUBLE_GET(AVAssetTrack, AVAssetTrack, nominalFrameRate, nominalFrameRate)
ANY_METHOD(AVAssetTrack, timeRange, PARSE_NONE, avkit_cmtimerange_new(return_value, [SELF(AVAssetTrack) timeRange]);)
ZEND_METHOD(AVAssetTrack, formatDescriptions)
{
	ZEND_PARSE_PARAMETERS_NONE();

	AVKIT_BEGIN
		array_init(return_value);
		for (id desc in [SELF(AVAssetTrack) formatDescriptions]) {
			zval boxed;
			avkit_box_format_description(&boxed, (CMFormatDescriptionRef) desc);
			add_next_index_zval(return_value, &boxed);
		}
	AVKIT_END
}

/* AVAssetReaderOutput */
ANY_STR_GET(AVAssetReaderOutput, AVAssetReaderOutput, mediaType, mediaType)
ANY_BOOL_GET(AVAssetReaderOutput, AVAssetReaderOutput, alwaysCopiesSampleData, alwaysCopiesSampleData)
ANY_BOOL_SET(AVAssetReaderOutput, AVAssetReaderOutput, setAlwaysCopiesSampleData, setAlwaysCopiesSampleData)
ZEND_METHOD(AVAssetReaderOutput, copyNextSampleBuffer)
{
	ZEND_PARSE_PARAMETERS_NONE();

	AVKIT_BEGIN
		CMSampleBufferRef sample = [SELF(AVAssetReaderOutput) copyNextSampleBuffer];

		avkit_box_cf(return_value, sample, avkit_ce_CMSampleBuffer);
		if (sample != NULL) {
			CFRelease(sample);
		}
	AVKIT_END
}

/* AVAssetReaderTrackOutput */
ZEND_METHOD(AVAssetReaderTrackOutput, assetReaderTrackOutputWithTrackOutputSettings)
{
	zend_object *track;
	HashTable *settings = NULL;

	ZEND_PARSE_PARAMETERS_START(2, 2)
		Z_PARAM_OBJ_OF_CLASS(track, avkit_ce_AVAssetTrack)
		Z_PARAM_ARRAY_HT_OR_NULL(settings)
	ZEND_PARSE_PARAMETERS_END();

	AVKIT_BEGIN
		NSDictionary *dictionary = nil;

		if (settings != NULL && (dictionary = avkit_nsdictionary(settings, 2)) == nil) {
			RETURN_THROWS();
		}
		avkit_box_objc(return_value, [CALLED assetReaderTrackOutputWithTrack:(AVAssetTrack *) AVKIT_ID(track) outputSettings:dictionary], CALLED_CE);
	AVKIT_END
}
ANY_OBJ_GET(AVAssetReaderTrackOutput, AVAssetReaderTrackOutput, track, track, avkit_ce_AVAssetTrack)

/* AVAssetReader */
ZEND_METHOD(AVAssetReader, assetReaderWithAssetError)
{
	zend_object *asset;
	zval *error_ref = NULL;

	ZEND_PARSE_PARAMETERS_START(1, 2)
		Z_PARAM_OBJ_OF_CLASS(asset, avkit_ce_AVAsset)
		Z_PARAM_OPTIONAL
		Z_PARAM_ZVAL(error_ref)
	ZEND_PARSE_PARAMETERS_END();

	AVKIT_BEGIN
		NSError *error = nil;

		avkit_box_objc(return_value, [CALLED assetReaderWithAsset:(AVAsset *) AVKIT_ID(asset) error:&error], CALLED_CE);
		avkit_nserror_out(error_ref, error);
	AVKIT_END
}
ANY_OBJ_GET(AVAssetReader, AVAssetReader, asset, asset, avkit_ce_AVAsset)
ANY_ENUM_GET(AVAssetReader, AVAssetReader, status, status, avkit_ce_AVAssetReaderStatus, false)
ANY_METHOD(AVAssetReader, error, PARSE_NONE, avkit_nserror_new(return_value, [SELF(AVAssetReader) error]);)
ANY_METHOD(AVAssetReader, timeRange, PARSE_NONE, avkit_cmtimerange_new(return_value, [SELF(AVAssetReader) timeRange]);)
ZEND_METHOD(AVAssetReader, setTimeRange)
{
	zend_object *object;
	CMTimeRange range;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_OBJ_OF_CLASS(object, avkit_ce_CMTimeRange)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_cmtimerange_from(object, 1, &range)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		[SELF(AVAssetReader) setTimeRange:range];
	AVKIT_END
}
ANY_METHOD(AVAssetReader, canAddOutput, PARSE_OBJ(avkit_ce_AVAssetReaderOutput), RETURN_BOOL([SELF(AVAssetReader) canAddOutput:(AVAssetReaderOutput *) AVKIT_ID(v)]);)
ANY_OBJ_SET(AVAssetReader, AVAssetReader, addOutput, addOutput, avkit_ce_AVAssetReaderOutput, AVAssetReaderOutput *)
ANY_METHOD(AVAssetReader, startReading, PARSE_NONE, RETURN_BOOL([SELF(AVAssetReader) startReading]);)
ANY_VOID_METHOD(AVAssetReader, AVAssetReader, cancelReading, cancelReading)

/* AVPlayerItem */
ZEND_METHOD(AVPlayerItem, playerItemWithURL)
{
	zend_string *url;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_STR(url)
	ZEND_PARSE_PARAMETERS_END();

	AVKIT_BEGIN
		NSURL *made = avkit_url_from(url, 1);

		if (made == nil) {
			RETURN_THROWS();
		}
		avkit_box_objc(return_value, [CALLED playerItemWithURL:made], CALLED_CE);
	AVKIT_END
}
ANY_ENUM_GET(AVPlayerItem, AVPlayerItem, status, status, avkit_ce_AVPlayerItemStatus, false)
ANY_METHOD(AVPlayerItem, duration, PARSE_NONE, avkit_cmtime_new(return_value, [SELF(AVPlayerItem) duration]);)
ANY_METHOD(AVPlayerItem, error, PARSE_NONE, avkit_nserror_new(return_value, [SELF(AVPlayerItem) error]);)
ANY_METHOD(AVPlayerItem, outputs, PARSE_NONE, avkit_return_objects(return_value, [SELF(AVPlayerItem) outputs], avkit_ce_AVPlayerItemOutput);)
ANY_OBJ_SET(AVPlayerItem, AVPlayerItem, addOutput, addOutput, avkit_ce_AVPlayerItemOutput, AVPlayerItemOutput *)
ANY_OBJ_SET(AVPlayerItem, AVPlayerItem, removeOutput, removeOutput, avkit_ce_AVPlayerItemOutput, AVPlayerItemOutput *)

/* AVPlayerItemOutput */
ANY_METHOD(AVPlayerItemOutput, itemTimeForHostTime, PARSE_DOUBLE, avkit_cmtime_new(return_value, [SELF(AVPlayerItemOutput) itemTimeForHostTime:(CFTimeInterval) v]);)
ANY_METHOD(AVPlayerItemOutput, itemTimeForMachAbsoluteTime, PARSE_LONG, avkit_cmtime_new(return_value, [SELF(AVPlayerItemOutput) itemTimeForMachAbsoluteTime:(int64_t) v]);)
ANY_BOOL_GET(AVPlayerItemOutput, AVPlayerItemOutput, suppressesPlayerRendering, suppressesPlayerRendering)
ANY_BOOL_SET(AVPlayerItemOutput, AVPlayerItemOutput, setSuppressesPlayerRendering, setSuppressesPlayerRendering)

/* AVPlayerItemVideoOutput */
static void avkit_video_output_init(INTERNAL_FUNCTION_PARAMETERS, bool settings)
{
	HashTable *options = NULL;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_ARRAY_HT_OR_NULL(options)
	ZEND_PARSE_PARAMETERS_END();

	AVKIT_BEGIN
		NSDictionary *dictionary = nil;

		if (options != NULL && (dictionary = avkit_nsdictionary(options, 1)) == nil) {
			RETURN_THROWS();
		}
		AVPlayerItemVideoOutput *made = settings
			? [[CALLED alloc] initWithOutputSettings:dictionary]
			: [[CALLED alloc] initWithPixelBufferAttributes:dictionary];
		avkit_box_objc_owned(return_value, made, CALLED_CE);
	AVKIT_END
}
ZEND_METHOD(AVPlayerItemVideoOutput, initWithPixelBufferAttributes) { avkit_video_output_init(INTERNAL_FUNCTION_PARAM_PASSTHRU, false); }
ZEND_METHOD(AVPlayerItemVideoOutput, initWithOutputSettings) { avkit_video_output_init(INTERNAL_FUNCTION_PARAM_PASSTHRU, true); }
ZEND_METHOD(AVPlayerItemVideoOutput, hasNewPixelBufferForItemTime)
{
	zend_object *time;
	CMTime value;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_OBJ_OF_CLASS(time, avkit_ce_CMTime)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_cmtime_from(time, 1, &value)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		RETVAL_BOOL([SELF(AVPlayerItemVideoOutput) hasNewPixelBufferForItemTime:value]);
	AVKIT_END
}
ZEND_METHOD(AVPlayerItemVideoOutput, copyPixelBufferForItemTimeItemTimeForDisplay)
{
	zend_object *time;
	zval *display_ref = NULL;
	CMTime value;

	ZEND_PARSE_PARAMETERS_START(1, 2)
		Z_PARAM_OBJ_OF_CLASS(time, avkit_ce_CMTime)
		Z_PARAM_OPTIONAL
		Z_PARAM_ZVAL(display_ref)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_cmtime_from(time, 1, &value)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		CMTime display = kCMTimeInvalid;
		CVPixelBufferRef pixels = [SELF(AVPlayerItemVideoOutput) copyPixelBufferForItemTime:value itemTimeForDisplay:&display];

		avkit_box_image_buffer(return_value, pixels);
		if (pixels != NULL) {
			CFRelease(pixels);
		}
		if (display_ref != NULL) {
			zval boxed;
			avkit_cmtime_new(&boxed, display);
			ZEND_TRY_ASSIGN_REF_TMP(display_ref, &boxed);
		}
	AVKIT_END
}

/* AVPlayer */
ANY_METHOD(AVPlayer, playerWithPlayerItem, PARSE_OBJ_OR_NULL(avkit_ce_AVPlayerItem), avkit_box_objc(return_value, [CALLED playerWithPlayerItem:(AVPlayerItem *) OPTIONAL_ID(v)], CALLED_CE);)
ANY_VOID_METHOD(AVPlayer, AVPlayer, play, play)
ANY_VOID_METHOD(AVPlayer, AVPlayer, pause, pause)
ANY_DOUBLE_GET(AVPlayer, AVPlayer, rate, rate)
ANY_METHOD(AVPlayer, setRate, PARSE_DOUBLE, [SELF(AVPlayer) setRate:(float) v];)
ANY_METHOD(AVPlayer, currentTime, PARSE_NONE, avkit_cmtime_new(return_value, [SELF(AVPlayer) currentTime]);)
ZEND_METHOD(AVPlayer, seekToTime)
{
	zend_object *time;
	CMTime value;

	ZEND_PARSE_PARAMETERS_START(1, 1)
		Z_PARAM_OBJ_OF_CLASS(time, avkit_ce_CMTime)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_cmtime_from(time, 1, &value)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		[SELF(AVPlayer) seekToTime:value];
	AVKIT_END
}
ZEND_METHOD(AVPlayer, seekToTimeToleranceBeforeToleranceAfter)
{
	zend_object *time, *before, *after;
	CMTime value, tolerance_before, tolerance_after;

	ZEND_PARSE_PARAMETERS_START(3, 3)
		Z_PARAM_OBJ_OF_CLASS(time, avkit_ce_CMTime)
		Z_PARAM_OBJ_OF_CLASS(before, avkit_ce_CMTime)
		Z_PARAM_OBJ_OF_CLASS(after, avkit_ce_CMTime)
	ZEND_PARSE_PARAMETERS_END();
	if (!avkit_cmtime_from(time, 1, &value) || !avkit_cmtime_from(before, 2, &tolerance_before) || !avkit_cmtime_from(after, 3, &tolerance_after)) {
		RETURN_THROWS();
	}

	AVKIT_BEGIN
		[SELF(AVPlayer) seekToTime:value toleranceBefore:tolerance_before toleranceAfter:tolerance_after];
	AVKIT_END
}
ANY_BOOL_GET(AVPlayer, AVPlayer, isMuted, isMuted)
ANY_BOOL_SET(AVPlayer, AVPlayer, setMuted, setMuted)
ANY_DOUBLE_GET(AVPlayer, AVPlayer, volume, volume)
ANY_METHOD(AVPlayer, setVolume, PARSE_DOUBLE, [SELF(AVPlayer) setVolume:(float) v];)
ANY_ENUM_GET(AVPlayer, AVPlayer, timeControlStatus, timeControlStatus, avkit_ce_AVPlayerTimeControlStatus, false)
ANY_ENUM_GET(AVPlayer, AVPlayer, actionAtItemEnd, actionAtItemEnd, avkit_ce_AVPlayerActionAtItemEnd, false)
ANY_ENUM_SET(AVPlayer, AVPlayer, setActionAtItemEnd, setActionAtItemEnd, avkit_ce_AVPlayerActionAtItemEnd, AVPlayerActionAtItemEnd)
ANY_OBJ_GET(AVPlayer, AVPlayer, currentItem, currentItem, avkit_ce_AVPlayerItem)
ANY_OBJ_SET_OR_NULL(AVPlayer, AVPlayer, replaceCurrentItemWithPlayerItem, replaceCurrentItemWithPlayerItem, avkit_ce_AVPlayerItem, AVPlayerItem *)

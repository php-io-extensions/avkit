<?php

/** @generate-class-entries */

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVPlayerItemDidPlayToEndTimeNotification)
 */
const AVPlayerItemDidPlayToEndTimeNotification = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVPlayerItemFailedToPlayToEndTimeNotification)
 */
const AVPlayerItemFailedToPlayToEndTimeNotification = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVPlayerItemFailedToPlayToEndTimeErrorKey)
 */
const AVPlayerItemFailedToPlayToEndTimeErrorKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVMediaTypeVideo)
 */
const AVMediaTypeVideo = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVMediaTypeAudio)
 */
const AVMediaTypeAudio = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVFormatIDKey)
 */
const AVFormatIDKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVSampleRateKey)
 */
const AVSampleRateKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVNumberOfChannelsKey)
 */
const AVNumberOfChannelsKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVLinearPCMBitDepthKey)
 */
const AVLinearPCMBitDepthKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVLinearPCMIsFloatKey)
 */
const AVLinearPCMIsFloatKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVLinearPCMIsBigEndianKey)
 */
const AVLinearPCMIsBigEndianKey = UNKNOWN;

/**
 * @var string
 * @cvalue avkit_cfstring_constant((CFStringRef) AVLinearPCMIsNonInterleaved)
 */
const AVLinearPCMIsNonInterleaved = UNKNOWN;

/**
 * @var int
 * @cvalue kAudioFormatLinearPCM
 */
const kAudioFormatLinearPCM = UNKNOWN;

/**
 * @var int
 * @cvalue kAudioFormatFlagIsFloat
 */
const kAudioFormatFlagIsFloat = UNKNOWN;

/**
 * @var int
 * @cvalue kAudioFormatFlagIsSignedInteger
 */
const kAudioFormatFlagIsSignedInteger = UNKNOWN;

/**
 * @var int
 * @cvalue kAudioFormatFlagIsPacked
 */
const kAudioFormatFlagIsPacked = UNKNOWN;

/**
 * @var int
 * @cvalue kAudioFormatFlagIsNonInterleaved
 */
const kAudioFormatFlagIsNonInterleaved = UNKNOWN;

/**
 * @not-serializable
 */
class AVAsset
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    public function duration(): CMTime {}

    /** @return AVAssetTrack[] */
    public function tracks(): array {}

    /** @return AVAssetTrack[] */
    public function tracksWithMediaType(string $mediaType): array {}
}

/**
 * @not-serializable
 */
class AVURLAsset extends AVAsset
{
    /** $URL is the NSURL's string; one NSURL cannot read is a ValueError. $options is an NSDictionary: string keys, string, int, float, bool or avkit object values. */
    public static function URLAssetWithURLOptions(string $URL, ?array $options): static {}

    /** The NSURL's absoluteString. */
    public function URL(): string {}
}

/**
 * @not-serializable
 */
class AVAssetTrack
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    public function trackID(): int {}

    public function mediaType(): string {}

    /** The CGSize as [width, height]. */
    public function naturalSize(): array {}

    public function nominalFrameRate(): float {}

    public function timeRange(): CMTimeRange {}

    /** @return CMFormatDescription[] */
    public function formatDescriptions(): array {}
}

enum AVAssetReaderStatus: int
{
    case UNKNOWN = 0;
    case READING = 1;
    case COMPLETED = 2;
    case FAILED = 3;
    case CANCELLED = 4;
}

/**
 * @not-serializable
 */
class AVAssetReaderOutput
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    public function mediaType(): string {}

    public function alwaysCopiesSampleData(): bool {}

    public function setAlwaysCopiesSampleData(bool $alwaysCopiesSampleData): void {}

    public function copyNextSampleBuffer(): ?CMSampleBuffer {}
}

/**
 * @not-serializable
 */
class AVAssetReaderTrackOutput extends AVAssetReaderOutput
{
    /** $outputSettings is an NSDictionary: string keys, string, int, float, bool or avkit object values. */
    public static function assetReaderTrackOutputWithTrackOutputSettings(AVAssetTrack $track, ?array $outputSettings): static {}

    public function track(): AVAssetTrack {}
}

/**
 * @not-serializable
 */
class AVAssetReader
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    /** $outError receives the NSError as ['domain', 'code', 'localizedDescription'], or null. */
    public static function assetReaderWithAssetError(AVAsset $asset, ?array &$outError = null): ?static {}

    public function asset(): AVAsset {}

    public function status(): AVAssetReaderStatus {}

    /** The NSError as ['domain', 'code', 'localizedDescription'], or null. */
    public function error(): ?array {}

    public function timeRange(): CMTimeRange {}

    public function setTimeRange(CMTimeRange $timeRange): void {}

    public function canAddOutput(AVAssetReaderOutput $output): bool {}

    public function addOutput(AVAssetReaderOutput $output): void {}

    public function startReading(): bool {}

    public function cancelReading(): void {}
}

enum AVPlayerItemStatus: int
{
    case UNKNOWN = 0;
    case READY_TO_PLAY = 1;
    case FAILED = 2;
}

/**
 * @not-serializable
 */
class AVPlayerItem
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    /** $URL is the NSURL's string; one NSURL cannot read is a ValueError. */
    public static function playerItemWithURL(string $URL): static {}

    public function status(): AVPlayerItemStatus {}

    public function duration(): CMTime {}

    /** The NSError when status is FAILED, as ['domain', 'code', 'localizedDescription']. */
    public function error(): ?array {}

    /** @return AVPlayerItemOutput[] */
    public function outputs(): array {}

    public function addOutput(AVPlayerItemOutput $output): void {}

    public function removeOutput(AVPlayerItemOutput $output): void {}
}

/**
 * @not-serializable
 */
class AVPlayerItemOutput
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    public function itemTimeForHostTime(float $hostTimeInSeconds): CMTime {}

    public function itemTimeForMachAbsoluteTime(int $machAbsoluteTime): CMTime {}

    public function suppressesPlayerRendering(): bool {}

    public function setSuppressesPlayerRendering(bool $suppressesPlayerRendering): void {}
}

/**
 * @not-serializable
 */
class AVPlayerItemVideoOutput extends AVPlayerItemOutput
{
    /** $pixelBufferAttributes is an NSDictionary: string keys, string, int, float, bool or avkit object values. */
    public static function initWithPixelBufferAttributes(?array $pixelBufferAttributes): static {}

    /** $outputSettings is an NSDictionary: string keys, string, int, float, bool or avkit object values. */
    public static function initWithOutputSettings(?array $outputSettings): static {}

    public function hasNewPixelBufferForItemTime(CMTime $itemTime): bool {}

    /** $outItemTimeForDisplay becomes the time the returned picture is for. */
    public function copyPixelBufferForItemTimeItemTimeForDisplay(CMTime $itemTime, ?CMTime &$outItemTimeForDisplay = null): ?CVPixelBuffer {}
}

enum AVPlayerTimeControlStatus: int
{
    case PAUSED = 0;
    case WAITING_TO_PLAY_AT_SPECIFIED_RATE = 1;
    case PLAYING = 2;
}

enum AVPlayerActionAtItemEnd: int
{
    case ADVANCE = 0;
    case PAUSE = 1;
    case NONE = 2;
}

/**
 * @not-serializable
 */
class AVPlayer
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object, boxed as its nearest avkit class; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    public static function playerWithPlayerItem(?AVPlayerItem $item): static {}

    public function play(): void {}

    public function pause(): void {}

    public function rate(): float {}

    public function setRate(float $rate): void {}

    public function currentTime(): CMTime {}

    public function seekToTime(CMTime $time): void {}

    public function seekToTimeToleranceBeforeToleranceAfter(CMTime $time, CMTime $toleranceBefore, CMTime $toleranceAfter): void {}

    public function isMuted(): bool {}

    public function setMuted(bool $muted): void {}

    public function volume(): float {}

    public function setVolume(float $volume): void {}

    public function timeControlStatus(): AVPlayerTimeControlStatus {}

    public function actionAtItemEnd(): AVPlayerActionAtItemEnd {}

    public function setActionAtItemEnd(AVPlayerActionAtItemEnd $actionAtItemEnd): void {}

    public function currentItem(): ?AVPlayerItem {}

    public function replaceCurrentItemWithPlayerItem(?AVPlayerItem $item): void {}
}

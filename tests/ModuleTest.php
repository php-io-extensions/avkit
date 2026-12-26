<?php

declare(strict_types=1);

it('loads with its version, depending on no other extension', function () {
    expect(extension_loaded('avkit'))->toBeTrue()
        ->and(phpversion('avkit'))->toBe('0.12.2')
        ->and((new ReflectionExtension('avkit'))->getDependencies())->toBe([]);
});

it('declares the handle classes on no other extension\'s', function () {
    foreach ([AVAsset::class, AVAssetTrack::class, AVAssetReader::class, AVAssetReaderOutput::class, AVPlayerItem::class,
        AVPlayerItemOutput::class, AVPlayer::class, AVPlayerView::class, AVAudioFormat::class, AVAudioBuffer::class,
        AVAudioTime::class, AVAudioNode::class, AVAudioEngine::class, CVBuffer::class, CMSampleBuffer::class,
        CMBlockBuffer::class, CMFormatDescription::class] as $class) {
        $reflection = new ReflectionClass($class);

        expect($reflection->getExtensionName())->toBe('avkit')
            ->and($reflection->getParentClass())->toBeFalse();
    }
    expect(fn () => new AVAsset())->toThrow(Error::class)
        ->and(is_subclass_of(AVKitException::class, Exception::class))->toBeTrue();
});

it('hands an object to another extension by address and finds it again', function () {
    $asset = fixtureAsset();
    $track = $asset->tracksWithMediaType(AVMediaTypeVideo)[0];
    $format = $track->formatDescriptions()[0];

    expect(AVAsset::fromPointer($asset->pointer()))->toBe($asset)
        ->and(AVAssetTrack::fromPointer($track->pointer()))->toBe($track)
        ->and(CMFormatDescription::fromPointer($format->pointer()))->toBe($format)
        ->and(AVAsset::fromPointer(0))->toBeNull();
});

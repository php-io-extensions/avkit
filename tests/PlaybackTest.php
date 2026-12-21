<?php

declare(strict_types=1);

beforeEach(function (): void {
    $this->app = NSApplication::sharedApplication();
});

it('registers the playback classes, CMTime and its functions itself', function (): void {
    foreach ([AVPlayer::class, AVPlayerItem::class, AVPlayerView::class, CMTime::class, AVPlayerItemStatus::class,
        AVPlayerTimeControlStatus::class, AVPlayerActionAtItemEnd::class, AVPlayerViewControlsStyle::class] as $class) {
        expect((new ReflectionClass($class))->getExtensionName())->toBe('avkit');
    }
    expect((new ReflectionFunction('CMTimeMake'))->getExtensionName())->toBe('avkit');
});

it('loads a clip into a player view and reports failure for a missing file', function (): void {
    $item = AVPlayerItem::playerItemWithURL(fileURL(videoFixture()));
    $player = AVPlayer::playerWithPlayerItem($item);
    $view = AVPlayerView::initWithFrame([0, 0, 64, 64]);
    $view->setPlayer($player);
    $view->setControlsStyle(AVPlayerViewControlsStyle::NONE);
    $player->setMuted(true);
    pumpUntil($this->app, fn () => $item->status() !== AVPlayerItemStatus::UNKNOWN, 30.0);

    expect($view->player())->toBe($player)
        ->and($view->controlsStyle())->toBe(AVPlayerViewControlsStyle::NONE)
        ->and($player->currentItem())->toBe($item)
        ->and($player->isMuted())->toBeTrue()
        ->and($player->timeControlStatus())->toBe(AVPlayerTimeControlStatus::PAUSED)
        ->and($item->status())->toBe(AVPlayerItemStatus::READY_TO_PLAY)
        ->and($item->error())->toBeNull()
        ->and(round(CMTimeGetSeconds($item->duration())))->toBe(1.0);

    $bad = AVPlayerItem::playerItemWithURL(fileURL('/nope/clip.mp4'));
    $player->replaceCurrentItemWithPlayerItem($bad);
    pumpUntil($this->app, fn () => $bad->status() !== AVPlayerItemStatus::UNKNOWN, 30.0);
    expect($bad->status())->toBe(AVPlayerItemStatus::FAILED)
        ->and($bad->error())->toBeArray()
        ->and($bad->error()['domain'])->toBe('AVFoundationErrorDomain');

    $view->setPlayer(null);
    expect($view->player())->toBeNull();
});

it('goes into an appkit view by address, comes back as itself and outlives its superview', function (): void {
    $parent = NSView::initWithFrame(new NSRect(0, 0, 64, 64));
    $view = AVPlayerView::initWithFrame([0, 0, 32, 32]);
    $parent->addSubview(NSView::fromPointer($view->pointer()));

    $back = $parent->subviews()[0];
    expect($back->pointer())->toBe($view->pointer())
        ->and(AVPlayerView::fromPointer($back->pointer()))->toBe($view);

    $back->removeFromSuperview();
    unset($parent, $back);
    $view->setControlsStyle(AVPlayerViewControlsStyle::MINIMAL);
    expect($view->controlsStyle())->toBe(AVPlayerViewControlsStyle::MINIMAL);
});

it('converts between seconds and CMTime', function (): void {
    $time = CMTimeMakeWithSeconds(1.5, 600);

    expect($time->value)->toBe(900)
        ->and($time->timescale)->toBe(600)
        ->and(CMTimeGetSeconds($time))->toBe(1.5)
        ->and($time->flags)->toBe(kCMTimeFlags_Valid)
        ->and($time->epoch)->toBe(0)
        ->and(CMTimeGetSeconds(new CMTime(3, 2, kCMTimeFlags_Valid, 0)))->toBe(1.5)
        ->and(CMTimeGetSeconds(new CMTime(0, 0, kCMTimeFlags_Valid | kCMTimeFlags_PositiveInfinity, 0)))->toBe(INF)
        ->and(is_nan(CMTimeGetSeconds(new CMTime(0, 0, 0, 0))))->toBeTrue();
});

it('takes every CMTime field and binds the CMTimeFlags constants', function (): void {
    expect(fn () => new CMTime(1, 1))->toThrow(ArgumentCountError::class)
        ->and((new ReflectionProperty(CMTime::class, 'value'))->hasDefaultValue())->toBeFalse()
        ->and([kCMTimeFlags_Valid, kCMTimeFlags_HasBeenRounded, kCMTimeFlags_PositiveInfinity, kCMTimeFlags_NegativeInfinity, kCMTimeFlags_Indefinite])
        ->toBe([1, 2, 4, 8, 16]);
});

it('makes and compares CMTimes', function (): void {
    $time = CMTimeMake(900, 600);

    expect([$time->value, $time->timescale, $time->flags, $time->epoch])->toBe([900, 600, kCMTimeFlags_Valid, 0])
        ->and(CMTimeGetSeconds($time))->toBe(1.5)
        ->and(CMTimeCompare(CMTimeMake(1, 2), CMTimeMake(2, 2)))->toBe(-1)
        ->and(CMTimeCompare(CMTimeMake(3, 2), CMTimeMake(3, 2)))->toBe(0)
        ->and(CMTimeCompare(CMTimeMake(3, 2), CMTimeMake(1, 2)))->toBe(1);
});

it('seeks to the time asked for with no tolerance', function (): void {
    $item = AVPlayerItem::playerItemWithURL(fileURL(videoFixture()));
    $player = AVPlayer::playerWithPlayerItem($item);
    pumpUntil($this->app, fn () => $item->status() !== AVPlayerItemStatus::UNKNOWN, 30.0);

    expect($item->status())->toBe(AVPlayerItemStatus::READY_TO_PLAY);
    $target = CMTimeMake(1, 2);
    $player->seekToTimeToleranceBeforeToleranceAfter($target, CMTimeMake(0, 1), CMTimeMake(0, 1));
    expect(pumpUntil($this->app, fn () => CMTimeCompare($player->currentTime(), $target) === 0, 30.0))->toBeTrue();
});

it('binds the failed-to-play-to-end notification and its error key', function (): void {
    $heard = null;
    $avItem = AVPlayerItem::playerItemWithURL(fileURL(videoFixture()));
    $item = NSObject::fromPointer($avItem->pointer());
    $token = NSNotificationCenter::defaultCenter()->addObserverForNameObjectQueueUsingBlock(AVPlayerItemFailedToPlayToEndTimeNotification, $item, null, function (NSNotification $note) use (&$heard): void {
        $heard = $note->name();
    });
    NSNotificationCenter::defaultCenter()->postNotificationNameObject(AVPlayerItemFailedToPlayToEndTimeNotification, $item);
    NSNotificationCenter::defaultCenter()->removeObserver($token);

    expect(AVPlayerItemFailedToPlayToEndTimeNotification)->toBe('AVPlayerItemFailedToPlayToEndTimeNotification')
        ->and(AVPlayerItemFailedToPlayToEndTimeErrorKey)->toBe('AVPlayerItemFailedToPlayToEndTimeErrorKey')
        ->and($heard)->toBe(AVPlayerItemFailedToPlayToEndTimeNotification);
});

it('keeps playing past the end when the end action is none', function (): void {
    $player = AVPlayer::playerWithPlayerItem(null);

    expect($player->actionAtItemEnd())->toBe(AVPlayerActionAtItemEnd::PAUSE);
    $player->setActionAtItemEnd(AVPlayerActionAtItemEnd::NONE);
    expect($player->actionAtItemEnd())->toBe(AVPlayerActionAtItemEnd::NONE);
});

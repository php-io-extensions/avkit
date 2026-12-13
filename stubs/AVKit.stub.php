<?php

/** @generate-class-entries */

/** An NSException a framework raised, as its name and reason. */
final class AVKitException extends Exception {}

/** AVPlayerViewControlsStyleDefault is INLINE. */
enum AVPlayerViewControlsStyle: int
{
    case NONE = 0;
    case INLINE = 1;
    case FLOATING = 2;
    case MINIMAL = 3;
}

/**
 * An NSView. It goes into a view hierarchy through another extension: that extension's view class takes pointer().
 *
 * @not-serializable
 */
class AVPlayerView
{
    private function __construct() {}

    /** The object's address, for handing it to another extension. */
    public function pointer(): int {}

    /** The object at $pointer (another extension's pointer()), trusted to be this class's native object; 0 is null. */
    public static function fromPointer(int $pointer): ?static {}

    /** $frameRect is [x, y, width, height]. */
    public static function initWithFrame(array $frameRect): static {}

    public function player(): ?AVPlayer {}

    public function setPlayer(?AVPlayer $player): void {}

    public function controlsStyle(): AVPlayerViewControlsStyle {}

    public function setControlsStyle(AVPlayerViewControlsStyle $controlsStyle): void {}
}

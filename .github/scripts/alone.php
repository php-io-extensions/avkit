<?php

declare(strict_types=1);

// Run by cells.sh with php -n and only avkit loaded: the fixture clip opens and reads with no other extension.
require __DIR__.'/../../tests/Pest.php';

$asset = AVURLAsset::URLAssetWithURLOptions(fileURL(videoFixture()), null);

exit(! extension_loaded('appkit') && count($asset->tracks()) === 2
    && $asset->tracksWithMediaType(AVMediaTypeVideo)[0]->naturalSize() === [64.0, 48.0] ? 0 : 1);

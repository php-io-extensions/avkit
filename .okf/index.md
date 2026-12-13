---
okf_version: "0.2"
---

# ext-avkit

1:1 PHP bindings of AVFoundation, AVFAudio, AVKit, CoreMedia and CoreVideo, on avkit's own object model, depending on no other extension. Version 0.11.4. macOS only.

# API

* [Bindings](api/bindings.md) — Classes and functions by framework: playback, assets and readers, sample, block and pixel buffers, values.

# Architecture

* [On appkit](architecture/appkit.md) — avkit's own object model, boxing by class chain, `pointer()` / `fromPointer()` for handing objects to appkit or any extension, values as strings and arrays.
* [Decode path](architecture/decode-path.md) — URL → asset → reader → output → sample buffer → pixels or PCM; the fixture's numbers.
* [Errors](architecture/errors.md) — `NSError` as an array by reference, `AVKitException`, statuses as ints, no kept refusal.

# Runbooks

* [Build, install, test](runbooks/build.md) — `install-macos.sh`, Pest on both PHPs, the guard's tree check.

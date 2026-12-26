# Log

## 2026-12-13

* **Depends on no extension** (`2e6d358`): avkit no longer requires ext-appkit or compiles against its headers. Its own object model (`src/runtime.m`) boxes by class chain; every handle class is a root or extends an avkit class, with `pointer()` / `fromPointer()`; an `NSException` is `AVKitException`. An `NSURL` is a URL string (a `ValueError` for one `URLWithString:` cannot read), an `NSError` `['domain', 'code', 'localizedDescription']`, `naturalSize` `[width, height]`, `AVPlayerView::initWithFrame()` `[x, y, width, height]`. `AVPlayerView` keeps no main-thread gate. Tests join ext-appkit by address; it is a dev requirement. 41 passed, 2 skipped (probe builds only) on php@8.4 and php@8.4-zts. [on appkit](architecture/appkit.md), [errors](architecture/errors.md), [bindings](api/bindings.md)

## 2026-11-28

* **Version**: 0.11.4 in `PHP_AVKIT_VERSION` (`php_avkit.h`), the version test, the README and AGENTS, for the `config.m4` fix below.
* **Fix**: `config.m4` compiles into PHP beside appkit: it found appkit's header only in an installed PHP's include directory, empty in a php-src tree, so `--enable-appkit --enable-avkit` stopped at configure (venusian build's macOS runtime). It takes php-src's `ext/appkit` when there, and declares `PHP_ADD_EXTENSION_DEP([avkit], [appkit])`. Checked: php-src 8.4.28 compiled with both in, and the phpize install and suite on Homebrew 8.4 NTS and ZTS (40 passed, 2 skipped). [on appkit](architecture/appkit.md)
* **Version**: 0.11.3 in `PHP_AVKIT_VERSION` (`php_avkit.h`), the version test, the README, the bundle index and AGENTS; `ext-appkit` is `^0.11.3` in composer.json, the README and the build runbook; nothing else changed.

## 2026-11-27

* `AVPlayer` `seekToTime:toleranceBefore:toleranceAfter:` (`seekToTimeToleranceBeforeToleranceAfter()`); `AVPlayerItemFailedToPlayToEndTimeNotification` and `AVPlayerItemFailedToPlayToEndTimeErrorKey`. Measured: with zero tolerances a seek to 0.95 s on the fixture reads 0.95 s back. `tests/PlaybackTest.php`; 40 passed, 2 skipped (probe builds only) on php@8.4 and php@8.4-zts. [bindings](api/bindings.md)

## 2026-11-12

* Item video output and audio output for a player that draws its own pictures: `AVPlayerItemOutput`, `AVPlayerItemVideoOutput`, `AVPlayerItem` outputs, `AVPlayer` volume (AVFoundation); `AVAudioEngine`, nodes, `AVAudioFormat`, `AVAudioPCMBuffer`, `AVAudioTime` from the new `stubs/AVFAudio.stub.php` (`src/AVFAudio.m`). `tests/{VideoOutput,AudioEngine}Test.php`; 38 passed on php@8.4, php@8.4-zts and zhp. The engine test plays silence with the main mixer at 0. `AVAudioPlayerNode` `scheduleBuffer…` waits on a typemap entry for `AVAudioNodeCompletionHandler`. [bindings](api/bindings.md)

## 2026-11-11

* 0.11.2: repository, guarded as `objc`. Built on ext-appkit's object model through its installed `php_appkit_api.h`; requires appkit 0.11.2. [on appkit](architecture/appkit.md)
* Playback classes moved from ext-appkit: `AVPlayerItem`, `AVPlayer`, `AVPlayerView`, their enums, `AVPlayerItemDidPlayToEndTimeNotification`, `CMTime` with `CMTimeMake`, `CMTimeMakeWithSeconds`, `CMTimeGetSeconds`, `CMTimeCompare` (appkit's `CMTime::make()`, `makeWithSeconds()`, `getSeconds()` and `FLAG_*` are now the C names). `tests/PlaybackTest.php`.
* Decode path: assets, readers, sample, block and pixel buffers, format descriptions, `CMTimeRange`, `CMVideoDimensions`, `AudioStreamBasicDescription`. The fixture decodes to 10 BGRA frames and 44100 PCM samples. `tests/{TimeRange,Asset,Reader,Decode}Test.php`: 25 passed on php@8.4 and php@8.4-zts. [decode path](architecture/decode-path.md), [errors](architecture/errors.md), [bindings](api/bindings.md)

## 2026-12-21

* 0.12.0 uses standard C `offsetof` for PHP 8.6. Pest 5 tests use ext-appkit ^0.12.0, a paused video frame and an audio graph that needs no playback. CI covers Sequoia and Tahoe, with Homebrew publishing on version tags. See [build](runbooks/build.md).

## 2026-12-26

* **Version**: 0.12.2 in `PHP_AVKIT_VERSION` (`php_avkit.h`), the version test, the README, the bundle index and AGENTS. No 0.12.1 was released: the number matches ext-appkit's in the tap's `mackit` set. No API or behaviour change.
* **Tests**: ext-appkit stays a dev requirement for two things avkit does not bind: the main run loop, without which an `AVPlayerItem` never leaves `UNKNOWN` (measured with avkit loaded alone, 10 s), and the parent view an `AVPlayerView` goes into by address. The notification test asserts the two constants only; its post and observe went through ext-appkit and showed nothing of avkit. 40 passed, none skipped, on Homebrew PHP 8.4 and 8.5 NTS and ZTS and 8.6 NTS.
* **CI**: one job per macOS, on the runner its `RUNNER_MACOS_*` variable names: Sequoia builds and tests every PHP, Tahoe and Golden Gate one each (`.github/scripts/cells.sh`). ext-appkit comes from the tap as a user gets it; each module is first loaded with no other extension. Modules are cached by their sources, the suite has a five-minute limit, and a pushed tag starts no suite.
* **Homebrew**: `extra.venusian.system.brew.bottles` is `per-release` in `composer.json`, so the tap builds and tests avkit's bottles on each macOS release.

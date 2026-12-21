---
type: Runbook
title: Build, install, test
description: install-macos.sh into php84 and zhp; Pest on both; the guard's tree check.
resource: install-macos.sh
tags: [avkit, build, test]
status: draft
generated: { by: claude-opus/5.5, at: 2026-11-11T20:00:00-05:00 }
sources:
  - id: install
    resource: install-macos.sh
    title: installer
  - id: config
    resource: config.m4
    title: sources and frameworks
---

# Steps

1. Regenerate arginfo after a stub change: `php84 /opt/homebrew/opt/php@8.4/lib/php/build/gen_stub.php stubs`.
2. `./install-macos.sh`: builds in a temporary copy for Homebrew `php@8.4` and `php@8.4-zts`, ad-hoc signs, writes `30-avkit.ini`. No other extension is needed. `AVKIT_CONFIGURE=--enable-avkit-probes` builds the probe switch.[^install]
3. With ext-appkit ^0.12.0 installed, run `composer install` for Pest 5, then `php84 -d memory_limit=128M vendor/bin/pest` and `zhp -d memory_limit=128M vendor/bin/pest`; remove `vendor/` and `composer.lock` after. The tests need ext-appkit in the same PHPs (a dev requirement): they drive the run loop and notifications through it and hand it avkit objects by address.
4. `/opt/homebrew/bin/python3 ~/.agent-guards/ext-guard.py tree .` prints `clean` when the pre-commit hook will pass.

`config.m4` links `AVKIT_FRAMEWORKS` except CoreAudioTypes, which has headers and no library; it stays in the list so the guard reads `kAudioFormatLinearPCM`'s header. Every source is Objective-C, compiled `-fno-objc-arc`.[^config]

The CI matrix builds PHP 8.4–8.6 NTS and ZTS on Sequoia and Tahoe. It checks the fixture with AVKit alone before running Pest with AppKit. The Homebrew workflow dispatches version tags to the tap. Check the full support report with `php84 -d memory_limit=512M scripts/support.php --check` on the SDK recorded in SUPPORT.md.

[^install]: installer
[^config]: sources and frameworks

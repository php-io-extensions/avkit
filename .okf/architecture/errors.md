---
type: Module
title: Errors
description: How AVFoundation, CoreMedia and CoreVideo failures reach PHP; avkit keeps no refusal.
resource: src/AVFoundation.m
tags: [avkit, errors]
status: draft
generated: { by: claude-opus/5.5, at: 2026-11-11T20:00:00-05:00 }
sources:
  - id: avf
    resource: src/AVFoundation.m
    title: "assetReaderWithAsset:error:"
  - id: cm
    resource: src/CoreMedia.m
    title: CMBlockBufferCopyDataBytes, value-class readers
---

# Overview

* `NSError**` is `?array &$error = null` in native position: `AVAssetReader::assetReaderWithAssetError($asset, $error)` returns `null` and sets `$error` to `['domain', 'code', 'localizedDescription']`, or sets it to `null`. `AVAssetReader::error()` and `AVPlayerItem::error()` answer the same array or `null`. The error is copied, not handed out by address: AVFoundation's errors are autoreleased.[^avf]
* An `NSException` raised inside a call becomes `AVKitException` (`AVKIT_BEGIN` / `AVKIT_END`). That is translation, not a refusal.
* CoreMedia and CoreVideo statuses (`OSStatus`, `CVReturn`) are the returned `int`. `CMBlockBufferCopyDataBytes` touches `$destination` only when it returns 0; its buffer comes from `zend_string_safe_alloc`, so a negative or huge length ends in PHP's memory fatal, not in native code.[^cm]
* Value readers throw while reading PHP's value, before any native call; they are `helpers.marshal` in `bindings.json`: `avkit_cmtime_from` and `avkit_cmtimerange_from` (`Error` / `ValueError` for an unset property), `avkit_nsdictionary` (`ValueError` for an int key, `TypeError` for a value it cannot convert), `avkit_url_from` (`ValueError` for a string `URLWithString:` cannot read) and `avkit_rect_from` (`ValueError` for anything but four numbers).
* No kept refusal: `sites` is empty, and `AVPlayerView` has no main-thread gate (see [on appkit](appkit.md)). `tests/Probes/CompletionHandlerTest.php` probes `scheduleBuffer…CompletionHandler` selectors that are not bound, so it fails on a probe build and skips on any other.

[^avf]: assetReaderWithAsset:error:
[^cm]: CMBlockBufferCopyDataBytes, value-class readers

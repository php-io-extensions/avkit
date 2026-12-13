---
type: Module
title: On appkit
description: avkit has its own object model and depends on no other extension; an object crosses to ext-appkit, or any extension, by address.
resource: src/runtime.m
tags: [avkit, appkit, zend, lifetime]
status: draft
generated: { by: claude-opus/5.5, at: 2026-12-13T12:00:00-05:00 }
sources:
  - id: runtime
    resource: src/runtime.m
    title: object model, boxing, value readers
  - id: header
    resource: src/runtime.h
    title: AVKIT_ROOT, AVKIT_MAP, AVKIT_CF_CLASS, AVKIT_HANDLE_METHODS, ANY_* accessors
  - id: module
    resource: src/avkit.m
    title: module entry, globals, MINIT order
  - id: config
    resource: config.m4
    title: sources and frameworks
---

# Overview

* No dependency: the module entry declares no `zend_module_dep`, `config.m4` compiles against no other extension's headers, and `install-macos.sh` installs into a PHP with no other extension loaded. `php -n -d extension=avkit` reads a clip.[^module]
* Object model: `avkit_object` holds a retained `id` or `CFTypeRef` (`cf` picks `CFRelease()` or `-release` on free); `AVKIT_G(boxes)` maps each native address to its one PHP object, per thread. Handles have a private constructor, no clone, no compare.[^runtime]
* Classes: every handle class is a root (`AVAsset`, `AVPlayerItem`, `AVPlayerView`, `CVBuffer`, `CMSampleBuffer`, …) or extends an avkit class (`AVURLAsset extends AVAsset`). `AVKIT_ROOT(name)` / `AVKIT_MAP(name, parent)` register an Objective-C class and add it to avkit's class map; `AVKIT_CF_CLASS_ROOT` / `AVKIT_CF_CLASS` register a CF type's class.[^header]
* Boxing: `avkit_box_objc(rv, obj, ce)` answers the PHP object already holding `obj`, else walks `obj`'s class chain to the nearest mapped class that is a kind of the declared `ce` (an `AVAudioEngine`'s `outputNode` is an `AVAudioOutputNode`), else `ce`. `avkit_box_objc_owned` takes an alloc/init +1 without a second retain. `avkit_box_cf(rv, ref, ce)` boxes a CF object as `ce`: `avkit_box_image_buffer` picks `CVPixelBuffer` by `CVPixelBufferGetTypeID()`, `avkit_box_format_description` the video or audio class by media type. A `Copy` result is released after boxing.[^runtime]
* Address hand-off: each root declares `pointer()` and `fromPointer()` (`AVKIT_HANDLE_METHODS`). `fromPointer()` trusts the address to hold the called class's native object, boxes it through the same identity table (so `AVAsset::fromPointer($asset->pointer())` is `$asset`) and answers null for 0. ext-appkit takes an avkit object the same way: `NSView::fromPointer($playerView->pointer())` goes into a view hierarchy, `NSObject::fromPointer($item->pointer())` is a notification's object. The avkit object must outlive the address: a temporary's box is freed, and its object released, once `pointer()` returns.
* Values without another extension's classes: an `NSURL` is its string in (`avkit_url_from`: `URLWithString:`, a `ValueError` for a string it cannot read) and its `absoluteString` out; an `NSError` is `['domain', 'code', 'localizedDescription']`; `naturalSize` is `[width, height]`; `AVPlayerView::initWithFrame()` takes `[x, y, width, height]` (`avkit_rect_from`). An `NSDictionary` argument takes string, int, float, bool or avkit object values (`avkit_nsdictionary`).
* Exceptions: `AVKIT_BEGIN` / `AVKIT_END` turn an `NSException` into `AVKitException` (`avkit_throw_nsexception`).
* No main-thread gate: `AVPlayerView`'s own calls (make it, set its player and controls style, read them) ran off the main thread without a crash, also on a view the main thread had put in a window; putting a view in a window is the window extension's call, under its own gate. Bodies use avkit's `ANY_*` accessor macros.
* Frameworks: `config.m4` links Foundation, CoreFoundation (retain, release, type IDs), AppKit (`AVPlayerView` is an `NSView`), AVFoundation, AVFAudio, AVKit, CoreMedia and CoreVideo.[^config]

[^runtime]: object model, boxing, value readers
[^header]: AVKIT_ROOT, AVKIT_MAP, AVKIT_CF_CLASS, AVKIT_HANDLE_METHODS, ANY_* accessors
[^module]: module entry, globals, MINIT order
[^config]: sources and frameworks

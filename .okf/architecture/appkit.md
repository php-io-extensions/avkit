---
type: Module
title: On appkit
description: avkit's classes are ext-appkit objects; how avkit compiles against, loads after and boxes through appkit.
resource: src/runtime.h
tags: [avkit, appkit, zend, lifetime]
status: draft
generated: { by: claude-opus/5.5, at: 2026-11-11T20:00:00-05:00 }
sources:
  - id: runtime
    resource: src/runtime.h
    title: AVKIT_MAP, AVKIT_CF, value-class helpers
  - id: module
    resource: src/avkit.m
    title: ZEND_MOD_REQUIRED("appkit"), MINIT order
  - id: config
    resource: config.m4
    title: appkit header check, frameworks
---

# Overview

* Compile: compiled into PHP beside appkit (`--enable-appkit --enable-avkit` in php-src, as venusian build makes a runtime), `config.m4` adds `-I<php-src>/ext/appkit` and `PHP_ADD_EXTENSION_DEP([avkit], [appkit])` orders the two; as a phpize build it adds `-I$(php-config --include-dir)/ext/appkit`. Either way it stops when `php_appkit_api.h` is missing there. appkit's installer and `PHP_INSTALL_HEADERS` put `php_appkit.h`, `php_appkit_api.h`, `src/runtime.h` and `src/controls.h` there.[^config]
* Load: `ZEND_MOD_REQUIRED("appkit")`; without appkit PHP warns "Cannot load module "avkit" because required module "appkit" is not loaded" and starts without avkit. `30-avkit.ini` sorts after `30-appkit.ini`, so appkit.so is loaded first.[^module]
* Symbols: avkit calls appkit's functions and reads its class entries directly (`appkit_object_setup`, `appkit_map_objc_class`, `appkit_box_objc`, `appkit_box_cf_as`, `appkit_ce_NSObject`, …). The bundle links with `-undefined dynamic_lookup`; they resolve against the loaded appkit.so.
* Objective-C classes: `AVKIT_MAP(name, parent)` registers the class on its appkit parent, gives it appkit's object model, and adds it to appkit's class map, so appkit's boxing (`appkit_box_objc`, e.g. `NSView::subviews()`) returns `AVPlayerView`, not `NSView`.[^runtime]
* CF types: `AVKIT_CF(name, parent)` registers on `CFType` (or an avkit CF parent). `appkit_box_cf_as(rv, ref, ce)` boxes as the given class: `CMSampleBuffer`, `CMBlockBuffer`, `CVPixelBuffer` (`avkit_box_image_buffer`: `CVImageBuffer` unless `CVPixelBufferGetTypeID()`), and `CMVideoFormatDescription` / `CMAudioFormatDescription` by `CMFormatDescriptionGetMediaType()` (`avkit_box_format_description`).
* Lifetime: one PHP object per native object (appkit's identity table), retained while PHP holds it. A +1 result (`copyNextSampleBuffer`) is released after boxing; a `Get` result is retained by the box.
* Bodies use appkit's `controls.h` macros (`ANY_METHOD`, `OBJ_GET`, …). The non-`ANY_` ones carry appkit's main-thread gate (`main-thread-appkit-ui`): only `AVPlayerView` uses them.

[^config]: appkit header check, frameworks
[^module]: ZEND_MOD_REQUIRED("appkit"), MINIT order
[^runtime]: AVKIT_MAP, AVKIT_CF, value-class helpers

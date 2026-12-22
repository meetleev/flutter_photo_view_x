## 0.2.0
* **Breaking / Behavior**: Removed `package:flutter/material.dart` dependency from `lib/` in favor of `package:flutter/widgets.dart`, making `photo_view_x` compatible with Material, Cupertino, and custom widget trees while fixing Flutter 3.47+ deprecation infos. Because `PhotoScaffold` no longer wraps `body` or `bottomSheet` in a Material `Scaffold`, wrap Material widgets requiring a `Material` ancestor (such as `IconButton`, `InkWell`, or `ListTile`) in a `Material` widget when placing them inside `body` or `bottomSheet`.
* `PhotoScaffold` now removes top `MediaQuery` padding from `body` when `appBar != null` and `extendBodyBehindAppBar` is `false`, matching standard scaffold behavior and preventing duplicate safe-area insets.
* Migrated `Viewport` caching to `scrollCacheExtent: ScrollCacheExtent.viewport(...)` and updated minimum Flutter SDK constraint to `>=3.41.0`.
* Fixed `DragGesturePageRouteBuilder` not forwarding `transitionsBuilder` to `PageRouteBuilder`.
* Fixed `PhotoView` not forwarding `minScale` and `maxScale` to `InteractiveViewerX`, defaulted `tapEnabled` to `true`, and switched `onDismiss` to `VoidCallback?`.
* Fixed `DragDownPop` reset animation to smoothly restore both offset to `Offset.zero` and scale back to `_beginScale` (`1.0`), added null-safety guard on `localToGlobal`, and added division-by-zero protection when viewport height is zero.
* Fixed multi-touch focal point calculation (`math.max` instead of `math.min`) and added null checks in `PhotoViewGestureRecognizer`.
* Fixed `PhotoScaffold` to accept any `PreferredSizeWidget` as `appBar` and added `backgroundColor` and `fullScreenBackgroundColor` parameters.
* Fixed Flutter 3.47+ `RenderSliverFixedExtentBoxAdaptor` assertion error in `SpacingRenderSliverFillViewport` when `pageSpacing > 0`, and fixed trailing `pageSpacing` causing unwanted scroll extent on single-page galleries.
* Fixed `InteractiveViewerX` `TransformationController` ownership and listener cleanup so zoom state persists across parent rebuilds, removed duplicate `TransformationController`/`PanAxis` definitions, and never disposes externally supplied controllers.
* Fixed `InteractiveViewerX._onDoubleTap` listener accumulation, `scaleEnabled` enforcement, target scale clamping/fallback for low `maxScale`, and animation startup order bug that prevented double-tap zoom from running (calling `forward(from: 0)` after `addListener` caused `_handleScaleAnimation` to immediately detach itself while `isAnimating` was still `false`).
* Fixed `InteractiveViewerX` not reporting scale changes to `onScaleChange` during pinch, trackpad/scroll, or external `TransformationController` updates, preventing accidental drag-down-to-dismiss while zoomed in.
* Added optional `transformationController`, `scaleEnabled`, `panEnabled`, and `dismissThreshold` parameters to `PhotoView`.
* Added `IgnorePointer` and `ExcludeSemantics` isolation for hidden `PhotoAppBar` in full-screen mode, switched to `MediaQuery.sizeOf`, removed stale `RenderBox` caching, and removed unused notification classes.
* Cleaned up unused example pages and dependency, fixed README preview GIF URL, eliminated all `dart doc` warnings, added API documentation for public symbols, added `.pubignore`, and added unit/widget tests.

## 0.1.0
* Fix issue that pageSpacing not work as expected after flutter 3.22.0
* Min iOS is 13.0
* Updated minimum supported SDK version to Flutter 3.35.0/Dart 3.9.0

## 0.0.4

* fixed some bugs.

## 0.0.3

* fixed double tap animation.

## 0.0.2

* Flutter SDK min version is 3.10.0.

## 0.0.1+2

* Aligns Dart and Flutter SDK constraints.

## 0.0.1+1

* initial release.

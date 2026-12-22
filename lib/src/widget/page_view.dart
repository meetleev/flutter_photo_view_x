import 'dart:core';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:photo_view_x/src/gesture/gesture_detector.dart';
import 'page_view/page_view.dart';

/// A page view widget optimized for photo galleries, supporting configurable
/// spacing between pages and seamless gesture coordination with [PhotoView].
class PhotoPageView extends StatelessWidget {
  /// The axis along which the page view scrolls. Defaults to [Axis.horizontal].
  final Axis scrollDirection;

  /// Whether the page view scrolls in the reading direction. Defaults to `false`.
  final bool reverse;

  /// Controls the page view position and configures inter-page spacing.
  final SpacingPageController? controller;

  /// How the page view responds to user input.
  final ScrollPhysics? physics;

  /// Whether scrolling snaps cleanly to page boundaries. Defaults to `true`.
  final bool pageSnapping;

  /// Called whenever the page in the center of the viewport changes.
  final ValueChanged<int>? onPageChanged;

  /// Builds pages on demand for the given index.
  final IndexedWidgetBuilder itemBuilder;

  /// Called to find the new index of a child based on its key.
  final ChildIndexGetter? findChildIndexCallback;

  /// Total number of pages to display, or `null` for an unbounded list.
  final int? itemCount;

  /// Determines when drag gesture behavior begins.
  final DragStartBehavior dragStartBehavior;

  /// Whether adjacent pages participate in implicit accessibility scrolling.
  final bool allowImplicitScrolling;

  /// Restoration ID to save and restore the scroll offset of the page view.
  final String? restorationId;

  /// The content clipping behavior. Defaults to [Clip.hardEdge].
  final Clip clipBehavior;

  /// Defines how scrollable widgets behave in this subtree.
  final ScrollBehavior? scrollBehavior;

  /// Whether to add padding to both ends when `viewportFraction < 1.0`.
  final bool padEnds;

  /// Creates a [PhotoPageView].
  const PhotoPageView({
    super.key,
    required this.itemBuilder,
    this.scrollDirection = Axis.horizontal,
    this.reverse = false,
    this.pageSnapping = true,
    this.dragStartBehavior = DragStartBehavior.start,
    this.allowImplicitScrolling = false,
    this.padEnds = true,
    this.clipBehavior = Clip.hardEdge,
    this.controller,
    this.physics,
    this.onPageChanged,
    this.findChildIndexCallback,
    this.itemCount,
    this.restorationId,
    this.scrollBehavior,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollGestureDetectorProvider(
      scrollDirection: scrollDirection,
      child: SpacingPageView.builder(
        itemBuilder: itemBuilder,
        scrollDirection: scrollDirection,
        reverse: reverse,
        controller: controller,
        physics: physics,
        pageSnapping: pageSnapping,
        onPageChanged: onPageChanged,
        findChildIndexCallback: findChildIndexCallback,
        itemCount: itemCount,
        dragStartBehavior: dragStartBehavior,
        restorationId: restorationId,
        clipBehavior: clipBehavior,
        scrollBehavior: scrollBehavior,
        padEnds: padEnds,
        allowImplicitScrolling: allowImplicitScrolling,
      ),
    );
  }
}

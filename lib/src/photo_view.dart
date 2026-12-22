import 'package:flutter/widgets.dart';
import 'package:photo_view_x/src/gesture/boundary_hit_detector.dart';

import 'drag_down_pop.dart';
import 'notification.dart';
import 'widget/interactive_viewer.dart';

enum _PanDirection { none, vertical }

/// A widget that displays its [child] with pinch-to-zoom, double-tap zoom,
/// panning, and vertical drag-down-to-dismiss gestures.
///
/// When used inside a [PhotoScaffold], tapping dispatches a notification to
/// toggle full-screen mode and dragging down fades the background before
/// dismissing the route.
class PhotoView extends StatefulWidget {
  /// The content (typically an image or [Hero]) to display and interact with.
  final Widget child;

  /// Optional callback invoked when the user taps the photo while [tapEnabled]
  /// is `true`.
  final GestureTapCallback? onTap;

  /// Whether single-tap gestures trigger [onTap] and full-screen toggling.
  ///
  /// Defaults to `true`.
  final bool tapEnabled;

  /// Optional callback invoked when a vertical drag exceeds [dismissThreshold].
  final VoidCallback? onDismiss;

  /// The maximum allowed zoom scale. Defaults to `2.5`.
  final double maxScale;

  /// The minimum allowed zoom scale. Defaults to `1.0`.
  final double minScale;

  /// Optional controller for reading or modifying the zoom/pan transformation.
  ///
  /// When provided, the caller retains ownership and is responsible for
  /// disposing it.
  final TransformationController? transformationController;

  /// Whether pinch and double-tap scaling gestures are enabled.
  ///
  /// Defaults to `true`.
  final bool scaleEnabled;

  /// Whether panning gestures are enabled. Defaults to `true`.
  final bool panEnabled;

  /// Vertical downward drag distance (in logical pixels) required to trigger
  /// dismissal. Defaults to `100.0`.
  final double dismissThreshold;

  /// Creates a [PhotoView].
  const PhotoView({
    super.key,
    required this.child,
    this.onTap,
    this.tapEnabled = true,
    this.onDismiss,
    this.maxScale = 2.5,
    this.minScale = 1,
    this.transformationController,
    this.scaleEnabled = true,
    this.panEnabled = true,
    this.dismissThreshold = 100.0,
  }) : assert(minScale > 0),
       assert(maxScale >= minScale),
       assert(dismissThreshold > 0);

  @override
  State<StatefulWidget> createState() => PhotoViewState();
}

/// The state for a [PhotoView] widget.
class PhotoViewState extends State<PhotoView> {
  final GlobalKey<DragDownPopState> _dragDownPopKey = GlobalKey();

  bool _isPanEvent(int pointerCount, [double scale = 1.0]) =>
      1 == pointerCount && 1.0 == scale;
  _PanDirection _panDirection = _PanDirection.none;
  double? _scale;
  late Size _screenSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.sizeOf(context);
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewerX(
      onTap: widget.tapEnabled ? _onTap : null,
      onInteractionStart: _onInteractionStart,
      onInteractionUpdate: _onInteractionUpdate,
      onInteractionEnd: _onInteractionEnd,
      onScaleChange: _onScaleChange,
      transformationController: widget.transformationController,
      scaleEnabled: widget.scaleEnabled,
      panEnabled: widget.panEnabled,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      scaleBoundaries: ScaleBoundaries(
        childSize: _screenSize,
        outerSize: _screenSize,
      ),
      child: DragDownPop(
        key: _dragDownPopKey,
        onDismiss: widget.onDismiss,
        dismissThreshold: widget.dismissThreshold,
        child: widget.child,
      ),
    );
  }

  void _onInteractionStart(ScaleStartDetails details) {
    if (_isPanEvent(details.pointerCount)) {
      _panStart(
        DragStartDetails(
          globalPosition: details.focalPoint,
          localPosition: details.localFocalPoint,
        ),
      );
    }
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    if (_isPanEvent(details.pointerCount, details.scale)) {
      final updateDetails = DragUpdateDetails(
        globalPosition: details.focalPoint,
        delta: details.focalPointDelta,
        localPosition: details.localFocalPoint,
      );
      _panUpdate(updateDetails);
    }
  }

  void _onInteractionEnd(ScaleEndDetails details) {
    if (_PanDirection.vertical == _panDirection) {
      _onVerticalDragEnd(DragEndDetails(velocity: details.velocity));
    }
    _panDirection = _PanDirection.none;
  }

  void _onTap() {
    TapGestureNotification().dispatch(context);
    widget.onTap?.call();
  }

  void _panStart(DragStartDetails dragStartDetails) {}

  void _panUpdate(DragUpdateDetails details) {
    _panUpdateDirection(details);
    if (_PanDirection.vertical == _panDirection) {
      _dragDownPopKey.currentState?.onPanUpdate(details);
    }
  }

  void _panUpdateDirection(DragUpdateDetails details) {
    final double scale = _scale ?? widget.minScale;
    if (scale > widget.minScale + 0.01) return;
    final delta = details.delta;
    if (delta.dy.abs() > delta.dx.abs()) {
      if (_PanDirection.vertical != _panDirection) {
        _panDirection = _PanDirection.vertical;
        _onVerticalDragStart(
          DragStartDetails(
            globalPosition: details.globalPosition,
            localPosition: details.localPosition,
          ),
        );
      }
      _onVerticalDragUpdate(
        DragUpdateDetails(
          delta: Offset(0, delta.dy),
          globalPosition: details.globalPosition,
          localPosition: details.localPosition,
          primaryDelta: delta.dy,
        ),
      );
    }
  }

  void _onVerticalDragStart(DragStartDetails details) {
    _dragDownPopKey.currentState?.onVerticalDragStart(details);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {}

  void _onVerticalDragEnd(DragEndDetails details) {
    _dragDownPopKey.currentState?.onVerticalDragEnd(details);
  }

  void _onScaleChange(double scale) {
    _scale = scale;
  }
}

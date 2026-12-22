import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'notification.dart';

class DragDownPop extends StatefulWidget {
  final Widget child;
  final VoidCallback? onDismiss;
  final double dismissThreshold;

  const DragDownPop({
    super.key,
    required this.child,
    this.onDismiss,
    this.dismissThreshold = 100.0,
  }) : assert(dismissThreshold > 0);

  @override
  State<StatefulWidget> createState() => DragDownPopState();
}

class DragDownPopState extends State<DragDownPop>
    with SingleTickerProviderStateMixin {
  late AnimationController _resetAnimationController;
  final ValueNotifier<double> _scaleNotifier = ValueNotifier<double>(1.0);
  final ValueNotifier<Offset> _offsetNotifier = ValueNotifier<Offset>(
    Offset.zero,
  );
  double _centerPosY = 0;
  Offset _resetOffset = Offset.zero;
  double _resetScale = 1.0;
  late Animation<double> _resetAnimation;
  double _beginScale = 1;
  final GlobalKey _childKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _resetAnimationController =
        AnimationController(
          duration: const Duration(milliseconds: 300),
          vsync: this,
        )..addListener(() {
          _offsetNotifier.value =
              Offset.lerp(_resetOffset, Offset.zero, _resetAnimation.value) ??
              Offset.zero;
          _scaleNotifier.value =
              _resetScale + (_beginScale - _resetScale) * _resetAnimation.value;
          final double value = _resetAnimation.value >= 1.0
              ? 0.0
              : (_centerPosY > 0
                    ? (_offsetNotifier.value.dy.abs() / _centerPosY).clamp(
                        0.0,
                        1.0,
                      )
                    : 0.0);
          DragUpdateNotification(
            dragType: DragType.vertical,
            value: value,
            reverse: true,
          ).dispatch(context);
        });
    _resetAnimation = CurvedAnimation(
      parent: _resetAnimationController,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _offsetNotifier,
      builder: (BuildContext context, Offset offset, Widget? child) =>
          Transform.translate(
            offset: offset,
            child: ValueListenableBuilder(
              valueListenable: _scaleNotifier,
              builder: (BuildContext context, double scale, Widget? child) =>
                  Transform.scale(
                    scale: scale,
                    child: RepaintBoundary(key: _childKey, child: widget.child),
                  ),
            ),
          ),
    );
  }

  void onVerticalDragStart(DragStartDetails details) {
    if (_resetAnimationController.isAnimating) {
      _resetAnimationController.stop();
    } else {
      _beginScale = _scaleNotifier.value;
    }
    DragStartNotification(dragType: DragType.vertical).dispatch(context);
  }

  void onPanUpdate(DragUpdateDetails details) {
    _offsetNotifier.value += details.delta;
    final renderBox =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) return;
    final pos = renderBox.localToGlobal(Offset.zero);
    0 < pos.dy
        ? _onAnimationUpdateByOffset()
        : _onAnimationUpdateReverseByOffset();
  }

  void _onAnimationUpdateReverseByOffset() {
    if (_centerPosY <= 0) return;
    final percent = (_offsetNotifier.value.dy.abs() / _centerPosY).clamp(
      0.0,
      1.0,
    );
    final lastScale = _scaleNotifier.value;
    if (lastScale != _beginScale) {
      final scaleOffset = lastScale + 0.5 * percent;
      _scaleNotifier.value = math.min(_beginScale, scaleOffset);
      final double fixPercent = _beginScale < scaleOffset ? 0 : percent;
      DragUpdateNotification(
        dragType: DragType.vertical,
        value: fixPercent,
        reverse: true,
      ).dispatch(context);
    }
  }

  void _onAnimationUpdateByOffset() {
    if (_centerPosY <= 0) return;
    final percent = (_offsetNotifier.value.dy.abs() / _centerPosY).clamp(
      0.0,
      1.0,
    );
    _scaleNotifier.value = 1 - 0.5 * percent;
    DragUpdateNotification(
      dragType: DragType.vertical,
      value: percent,
      reverse: false,
    ).dispatch(context);
  }

  void onVerticalDragEnd(DragEndDetails details) {
    final needPop = _offsetNotifier.value.dy > widget.dismissThreshold;
    if (needPop) {
      widget.onDismiss?.call();
    } else {
      _resetOffset = _offsetNotifier.value;
      _resetScale = _scaleNotifier.value;
      _resetAnimationController.forward(from: 0);
    }
    DragEndNotification(
      dragType: DragType.vertical,
      pop: needPop,
    ).dispatch(context);
  }

  @override
  void dispose() {
    _offsetNotifier.dispose();
    _scaleNotifier.dispose();
    _resetAnimationController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _centerPosY = MediaQuery.sizeOf(context).height * 0.5;
  }
}

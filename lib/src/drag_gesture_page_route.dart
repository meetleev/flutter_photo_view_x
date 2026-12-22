import 'package:flutter/widgets.dart';

Widget _defaultTransitionsBuilder(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  );
}

/// A [PageRouteBuilder] that keeps the route non-opaque so the underlying page
/// remains visible during drag-down-to-dismiss gestures.
class DragGesturePageRouteBuilder<T> extends PageRouteBuilder<T> {
  /// Creates a non-opaque page route with customizable transition animations.
  DragGesturePageRouteBuilder({
    required super.pageBuilder,
    super.settings,
    super.transitionsBuilder = _defaultTransitionsBuilder,
    super.transitionDuration,
    super.reverseTransitionDuration,
    super.barrierDismissible,
    super.fullscreenDialog,
    super.maintainState,
  }) : super(opaque: false);
}

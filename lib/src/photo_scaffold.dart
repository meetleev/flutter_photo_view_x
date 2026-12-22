import 'package:flutter/widgets.dart';
import 'package:photo_view_x/src/notification.dart';
import 'package:photo_view_x/src/widget/photo_app_bar.dart';
import 'package:photo_view_x/src/widget/photo_bottom_sheet.dart';

/// A lightweight scaffold tailored for photo viewing that coordinates
/// full-screen toggling and background fade transitions during drag-to-dismiss.
///
/// Built solely on `package:flutter/widgets.dart`, so it works with Material,
/// Cupertino, or custom widget trees without requiring a `Material` dependency.
///
/// Note: Because this widget no longer wraps [body] or [bottomSheet] in a
/// Material `Scaffold`, wrap Material widgets that require a `Material`
/// ancestor (such as `IconButton`, `InkWell`, or `ListTile`) in a `Material`
/// widget when placing them inside [body] or [bottomSheet].
class PhotoScaffold extends StatefulWidget {
  /// The primary content displayed behind the optional [appBar] and
  /// [bottomSheet].
  final Widget? body;

  /// An optional top bar that slides away and fades out in full-screen mode or
  /// while dragging down to dismiss.
  final PreferredSizeWidget? appBar;

  /// An optional bottom overlay widget hidden when in full-screen mode.
  final Widget? bottomSheet;

  /// Whether [body] extends behind the [appBar]. Defaults to `true`.
  final bool extendBodyBehindAppBar;

  /// The background color when not in full-screen mode.
  ///
  /// Defaults to solid white (`Color(0xFFFFFFFF)`).
  final Color backgroundColor;

  /// The background color when in full-screen mode.
  ///
  /// Defaults to solid black (`Color(0xFF000000)`).
  final Color fullScreenBackgroundColor;

  /// Creates a [PhotoScaffold].
  const PhotoScaffold({
    super.key,
    this.body,
    this.appBar,
    this.bottomSheet,
    this.extendBodyBehindAppBar = true,
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.fullScreenBackgroundColor = const Color(0xFF000000),
  });

  @override
  State<StatefulWidget> createState() => PhotoScaffoldState();
}

/// The state for a [PhotoScaffold] widget.
class PhotoScaffoldState extends State<PhotoScaffold>
    with SingleTickerProviderStateMixin {
  bool _isFullScreen = false;

  /// Whether the scaffold is currently displaying in full-screen mode.
  bool get isFullScreen => _isFullScreen;

  /// Toggles full-screen mode, animating the bars and updating the background.
  set isFullScreen(bool value) {
    setState(() {
      _isFullScreen = value;
      _updateBackgroundColor();
    });
    _updateBars();
    _animateController.value = 0;
  }

  late AnimationController _animateController;
  Animation<Color?>? _opacityAnimation;
  final GlobalKey<PhotoAppBarState> _appBarKey = GlobalKey();
  final GlobalKey<PhotoBottomSheetState> _bottomSheetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _animateController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        )..addListener(() {
          setState(() {});
        });
    _updateBackgroundColor();
  }

  @override
  void didUpdateWidget(covariant PhotoScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.backgroundColor != widget.backgroundColor ||
        oldWidget.fullScreenBackgroundColor !=
            widget.fullScreenBackgroundColor) {
      _updateBackgroundColor();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.paddingOf(context).top;
    final double appBarHeight = widget.appBar != null
        ? widget.appBar!.preferredSize.height + topPadding
        : 0.0;

    return NotificationListener<Notification>(
      onNotification: (Notification notification) {
        if (notification is TapGestureNotification) {
          isFullScreen = !_isFullScreen;
          return true;
        } else if (notification is DragStartNotification) {
          _updateBackgroundColor();
          return true;
        } else if (notification is DragUpdateNotification) {
          _animateController.value = notification.value;
          return true;
        } else if (notification is DragEndNotification) {
          if (notification.pop) {
            Navigator.pop(context);
          } else {
            _animateController.value = 0;
          }
          return true;
        }
        return false;
      },
      child: ColoredBox(
        color:
            _opacityAnimation?.value ??
            (_isFullScreen
                ? widget.fullScreenBackgroundColor
                : widget.backgroundColor),
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Color(0xFF000000),
            fontSize: 14,
            decoration: TextDecoration.none,
          ),
          child: Stack(
            children: [
              if (widget.body != null)
                Positioned(
                  top: widget.extendBodyBehindAppBar ? 0 : appBarHeight,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: widget.appBar != null && !widget.extendBodyBehindAppBar
                      ? MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: widget.body!,
                        )
                      : widget.body!,
                ),
              if (widget.appBar != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: appBarHeight,
                  child: IgnorePointer(
                    ignoring: _isFullScreen,
                    child: ExcludeSemantics(
                      excluding: _isFullScreen,
                      child: MediaQuery.removePadding(
                        context: context,
                        removeBottom: true,
                        child: PhotoAppBar(
                          key: _appBarKey,
                          parentAnimateController: _animateController,
                          child: widget.appBar!,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!_isFullScreen && widget.bottomSheet != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: PhotoBottomSheet(
                    key: _bottomSheetKey,
                    parentAnimateController: _animateController,
                    child: widget.bottomSheet!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animateController.dispose();
    super.dispose();
  }

  Future<void> _updateBars() async {
    await _appBarKey.currentState?.runAction(_isFullScreen);
  }

  void _updateBackgroundColor() {
    _opacityAnimation = ColorTween(
      begin: !_isFullScreen
          ? widget.backgroundColor
          : widget.fullScreenBackgroundColor,
      end: const Color(0x00000000),
    ).animate(_animateController);
  }
}

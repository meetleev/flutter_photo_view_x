import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view_x/photo_view_x.dart';
import 'package:photo_view_x/src/drag_down_pop.dart';
import 'package:photo_view_x/src/notification.dart';
import 'package:photo_view_x/src/widget/interactive_viewer.dart';

class _TestBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const _TestBar(this.title);

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 56, child: Center(child: Text(title)));
  }
}

Widget _buildTestApp({
  required GlobalKey<NavigatorState> navigatorKey,
  required Widget home,
}) {
  return WidgetsApp(
    navigatorKey: navigatorKey,
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
        PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
        ),
    home: home,
  );
}

void main() {
  group('PhotoScaffold', () {
    testWidgets('renders appBar, body, and bottomSheet without Material', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: Size(400, 800)),
            child: PhotoScaffold(
              appBar: _TestBar('TopBar'),
              body: Center(child: Text('BodyContent')),
              bottomSheet: SizedBox(height: 40, child: Text('BottomContent')),
            ),
          ),
        ),
      );

      expect(find.text('TopBar'), findsOneWidget);
      expect(find.text('BodyContent'), findsOneWidget);
      expect(find.text('BottomContent'), findsOneWidget);
    });

    testWidgets('toggles full screen and background color on tap', (
      tester,
    ) async {
      const normalBg = Color(0xFF112233);
      const fullScreenBg = Color(0xFF445566);
      final scaffoldKey = GlobalKey<PhotoScaffoldState>();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoScaffold(
              key: scaffoldKey,
              backgroundColor: normalBg,
              fullScreenBackgroundColor: fullScreenBg,
              appBar: const _TestBar('TopBar'),
              bottomSheet: const Text('BottomContent'),
              body: const PhotoView(
                child: ColoredBox(
                  color: Color(0xFFCCCCCC),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      );

      expect(scaffoldKey.currentState?.isFullScreen, isFalse);
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(PhotoScaffold),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        normalBg,
      );
      expect(find.text('BottomContent'), findsOneWidget);

      await tester.tap(find.byType(PhotoView));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(scaffoldKey.currentState?.isFullScreen, isTrue);
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(PhotoScaffold),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        fullScreenBg,
      );
      expect(find.text('BottomContent'), findsNothing);
      final appBarIgnore = tester.widget<IgnorePointer>(
        find
            .ancestor(
              of: find.text('TopBar'),
              matching: find.byType(IgnorePointer),
            )
            .first,
      );
      expect(appBarIgnore.ignoring, isTrue);
    });

    testWidgets('respects extendBodyBehindAppBar flag', (tester) async {
      double? bodyTopPadding;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 800),
              padding: EdgeInsets.only(top: 20),
            ),
            child: PhotoScaffold(
              extendBodyBehindAppBar: false,
              appBar: const _TestBar('TopBar'),
              body: Builder(
                builder: (context) {
                  bodyTopPadding = MediaQuery.paddingOf(context).top;
                  return const Text('Body');
                },
              ),
            ),
          ),
        ),
      );

      expect(tester.getTopLeft(find.text('Body')).dy, 76);
      expect(bodyTopPadding, 0.0);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 800),
              padding: EdgeInsets.only(top: 20),
            ),
            child: PhotoScaffold(
              extendBodyBehindAppBar: true,
              appBar: const _TestBar('TopBar'),
              body: Builder(
                builder: (context) {
                  bodyTopPadding = MediaQuery.paddingOf(context).top;
                  return const Text('Body');
                },
              ),
            ),
          ),
        ),
      );

      expect(tester.getTopLeft(find.text('Body')).dy, 0);
      expect(bodyTopPadding, 20.0);
    });
  });

  group('PhotoView', () {
    testWidgets('forwards minScale and maxScale to InteractiveViewerX', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              minScale: 1.2,
              maxScale: 4.0,
              child: Text('Photo'),
            ),
          ),
        ),
      );

      final viewer = tester.widget<InteractiveViewerX>(
        find.byType(InteractiveViewerX),
      );
      expect(viewer.minScale, 1.2);
      expect(viewer.maxScale, 4.0);
    });

    testWidgets('respects tapEnabled and invokes onTap', (tester) async {
      int tapCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              onTap: () => tapCount++,
              child: const ColoredBox(
                color: Color(0xFFCCCCCC),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PhotoView));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tapCount, 1);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              tapEnabled: false,
              onTap: () => tapCount++,
              child: const ColoredBox(
                color: Color(0xFFCCCCCC),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PhotoView));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tapCount, 1);
    });

    testWidgets('short vertical drag resets offset to zero', (tester) async {
      bool dismissed = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              onDismiss: () => dismissed = true,
              child: const SizedBox.expand(
                child: ColoredBox(color: Color(0xFFCCCCCC)),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PhotoView), const Offset(0, 50));
      await tester.pumpAndSettle();

      expect(dismissed, isFalse);
      final transforms = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(DragDownPop),
              matching: find.byType(Transform),
            ),
          )
          .toList();
      expect(transforms[0].transform.getTranslation().x, closeTo(0, 0.01));
      expect(transforms[0].transform.getTranslation().y, closeTo(0, 0.01));
      expect(transforms[1].transform.getMaxScaleOnAxis(), closeTo(1.0, 0.001));
    });

    testWidgets('interrupting reset animation restores offset and scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              child: SizedBox.expand(
                child: ColoredBox(color: Color(0xFFCCCCCC)),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PhotoView), const Offset(0, 60));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.drag(find.byType(PhotoView), const Offset(0, 20));
      await tester.pumpAndSettle();

      final transforms = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(DragDownPop),
              matching: find.byType(Transform),
            ),
          )
          .toList();
      expect(transforms[0].transform.getTranslation().x, closeTo(0, 0.01));
      expect(transforms[0].transform.getTranslation().y, closeTo(0, 0.01));
      expect(transforms[1].transform.getMaxScaleOnAxis(), closeTo(1.0, 0.001));
    });

    testWidgets('long vertical drag invokes onDismiss and pops route', (
      tester,
    ) async {
      bool dismissed = false;
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        _buildTestApp(navigatorKey: navKey, home: const Text('Home')),
      );

      navKey.currentState!.push(
        DragGesturePageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) =>
              PhotoScaffold(
                body: PhotoView(
                  onDismiss: () => dismissed = true,
                  child: const SizedBox.expand(child: Text('Detail')),
                ),
              ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);

      await tester.drag(find.byType(PhotoView), const Offset(0, 180));
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
      expect(find.text('Detail'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('DragDownPop handles vertical drag notifications', (
      tester,
    ) async {
      bool sawStart = false;
      bool sawUpdate = false;
      bool sawEnd = false;
      bool popped = false;
      final popKey = GlobalKey<DragDownPopState>();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: NotificationListener<Notification>(
              onNotification: (n) {
                if (n is DragStartNotification) sawStart = true;
                if (n is DragUpdateNotification) sawUpdate = true;
                if (n is DragEndNotification) {
                  sawEnd = true;
                  popped = n.pop;
                }
                return true;
              },
              child: DragDownPop(
                key: popKey,
                child: const SizedBox(width: 200, height: 200),
              ),
            ),
          ),
        ),
      );

      popKey.currentState!.onVerticalDragStart(DragStartDetails());
      popKey.currentState!.onPanUpdate(
        DragUpdateDetails(
          globalPosition: const Offset(100, 60),
          delta: const Offset(0, 60),
        ),
      );
      await tester.pump();
      popKey.currentState!.onPanUpdate(
        DragUpdateDetails(
          globalPosition: const Offset(100, 120),
          delta: const Offset(0, 60),
        ),
      );
      popKey.currentState!.onVerticalDragEnd(DragEndDetails());
      await tester.pump();

      expect(sawStart, isTrue);
      expect(sawUpdate, isTrue);
      expect(sawEnd, isTrue);
      expect(popped, isTrue);
    });

    testWidgets('preserves zoom state across parent rebuilds', (tester) async {
      final rebuildTick = ValueNotifier<int>(0);
      addTearDown(rebuildTick.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: ValueListenableBuilder<int>(
              valueListenable: rebuildTick,
              builder: (context, value, child) => PhotoView(
                key: const ValueKey('photo'),
                minScale: 1.0,
                maxScale: 3.0,
                child: ColoredBox(
                  color: const Color(0xFFCCCCCC),
                  child: SizedBox.expand(child: Text('$value')),
                ),
              ),
            ),
          ),
        ),
      );

      final state = tester.state<InteractiveViewerXState>(
        find.byType(InteractiveViewerX),
      );
      final zoomed = Matrix4.identity()..scaleByDouble(2.0, 2.0, 1.0, 1.0);
      state.transformationController.value = zoomed;
      await tester.pump();

      rebuildTick.value = 1;
      await tester.pump();

      expect(
        state.transformationController.value.getMaxScaleOnAxis(),
        closeTo(2.0, 0.001),
      );
    });

    testWidgets(
      'external TransformationController is not disposed on unmount',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 800)),
              child: PhotoView(
                transformationController: controller,
                child: const ColoredBox(
                  color: Color(0xFFCCCCCC),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        );

        controller.value = Matrix4.identity()
          ..scaleByDouble(1.8, 1.8, 1.0, 1.0);
        await tester.pump();

        await tester.pumpWidget(const SizedBox.shrink());
        expect(() => controller.value = Matrix4.identity(), returnsNormally);
      },
    );

    testWidgets('double tap clamps scale and respects scaleEnabled', (
      tester,
    ) async {
      final controller = TransformationController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              minScale: 1.0,
              maxScale: 1.2,
              transformationController: controller,
              child: const ColoredBox(
                color: Color(0xFFCCCCCC),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(PhotoView));
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1.2, 0.05));

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1.0, 0.05));

      final disabledController = TransformationController();
      addTearDown(disabledController.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              minScale: 1.0,
              maxScale: 3.0,
              scaleEnabled: false,
              transformationController: disabledController,
              child: const ColoredBox(
                color: Color(0xFFCCCCCC),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(disabledController.value.getMaxScaleOnAxis(), closeTo(1.0, 0.001));
    });

    testWidgets('respects custom dismissThreshold', (tester) async {
      bool dismissed = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: PhotoView(
              dismissThreshold: 200,
              onDismiss: () => dismissed = true,
              child: const ColoredBox(
                color: Color(0xFFCCCCCC),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(PhotoView), const Offset(0, 140));
      await tester.pumpAndSettle();
      expect(dismissed, isFalse);

      await tester.drag(find.byType(PhotoView), const Offset(0, 260));
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    });

    testWidgets(
      'vertical drag does not dismiss while zoomed in via controller',
      (tester) async {
        bool dismissed = false;
        final controller = TransformationController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 800)),
              child: PhotoView(
                transformationController: controller,
                onDismiss: () => dismissed = true,
                child: const ColoredBox(
                  color: Color(0xFFCCCCCC),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        );

        controller.value = Matrix4.identity()
          ..scaleByDouble(2.0, 2.0, 1.0, 1.0);
        await tester.pump();

        await tester.drag(find.byType(PhotoView), const Offset(0, 200));
        await tester.pumpAndSettle();
        expect(dismissed, isFalse);
      },
    );
  });

  group('PhotoPageView & SpacingPageController', () {
    testWidgets('swiping triggers onPageChanged and supports jumpToPage', (
      tester,
    ) async {
      final controller = SpacingPageController(initialPage: 0, pageSpacing: 20);
      addTearDown(controller.dispose);
      int reportedPage = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageStorage(
            bucket: PageStorageBucket(),
            child: PhotoPageView(
              controller: controller,
              itemCount: 3,
              onPageChanged: (page) => reportedPage = page,
              itemBuilder: (context, index) =>
                  Center(child: Text('Page $index')),
            ),
          ),
        ),
      );

      expect(find.text('Page 0'), findsOneWidget);

      await tester.drag(find.byType(PhotoPageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(reportedPage, 1);
      expect(controller.page?.round(), 1);

      controller.jumpToPage(2);
      await tester.pumpAndSettle();

      expect(reportedPage, 2);
      expect(find.text('Page 2'), findsOneWidget);
    });

    testWidgets('animateToPage moves to target page', (tester) async {
      final controller = SpacingPageController(initialPage: 0, pageSpacing: 16);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageStorage(
            bucket: PageStorageBucket(),
            child: PhotoPageView(
              controller: controller,
              itemCount: 3,
              itemBuilder: (context, index) =>
                  Center(child: Text('Page $index')),
            ),
          ),
        ),
      );

      controller.animateToPage(
        2,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      await tester.pumpAndSettle();

      expect(controller.page?.round(), 2);
      expect(find.text('Page 2'), findsOneWidget);
    });

    testWidgets('single page with pageSpacing has zero maxScrollExtent', (
      tester,
    ) async {
      final controller = SpacingPageController(initialPage: 0, pageSpacing: 30);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PageStorage(
            bucket: PageStorageBucket(),
            child: PhotoPageView(
              controller: controller,
              itemCount: 1,
              itemBuilder: (context, index) =>
                  Center(child: Text('Only Page $index')),
            ),
          ),
        ),
      );

      expect(find.text('Only Page 0'), findsOneWidget);
      expect(controller.position.maxScrollExtent, 0.0);
    });
  });

  group('DragGesturePageRouteBuilder', () {
    testWidgets('sets opaque false and uses custom transitionsBuilder', (
      tester,
    ) async {
      bool customBuilderCalled = false;
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        _buildTestApp(navigatorKey: navKey, home: const Text('Home')),
      );

      final route = DragGesturePageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const Text('Pushed'),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          customBuilderCalled = true;
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      );

      expect(route.opaque, isFalse);

      navKey.currentState!.push(route);
      await tester.pumpAndSettle();

      expect(customBuilderCalled, isTrue);
      expect(find.text('Pushed'), findsOneWidget);
    });

    testWidgets('applies default FadeTransition when none is provided', (
      tester,
    ) async {
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        _buildTestApp(navigatorKey: navKey, home: const Text('Home')),
      );

      navKey.currentState!.push(
        DragGesturePageRouteBuilder<void>(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Text('FadePage'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(FadeTransition), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.text('FadePage'), findsOneWidget);
    });
  });
}

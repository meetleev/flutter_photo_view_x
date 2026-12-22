import 'package:flutter/material.dart';
import 'package:photo_view_x/photo_view_x.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoViewX Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const PhotoGalleryDemo(),
    );
  }
}

class PhotoGalleryDemo extends StatelessWidget {
  const PhotoGalleryDemo({super.key});

  static const List<String> _images = <String>[
    'assets/images/1.jpeg',
    'assets/images/2.jpeg',
    'assets/images/3.jpeg',
    'assets/images/4.jpeg',
    'assets/images/5.jpeg',
    'assets/images/6.jpeg',
    'assets/images/7.jpeg',
    'assets/images/8.jpeg',
    'assets/images/9.jpeg',
    'assets/images/10.jpeg',
    'assets/images/11.jpeg',
    'assets/images/12.jpeg',
    'assets/images/13.jpeg',
    'assets/images/14.png',
    'assets/images/15.jpeg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery Page')),
      body: GridView.builder(
        itemCount: _images.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 1,
          crossAxisSpacing: 1,
        ),
        itemBuilder: (context, index) {
          final asset = _images[index];
          return GestureDetector(
            onTap: () => Navigator.of(context).push(
              DragGesturePageRouteBuilder<void>(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    PhotoViewerDemo(initialIndex: index, assets: _images),
                transitionDuration: const Duration(milliseconds: 300),
                reverseTransitionDuration: const Duration(milliseconds: 300),
              ),
            ),
            child: Hero(
              tag: asset,
              transitionOnUserGestures: true,
              child: Image.asset(asset, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }
}

class PhotoViewerDemo extends StatefulWidget {
  final int initialIndex;
  final List<String> assets;

  const PhotoViewerDemo({
    super.key,
    required this.initialIndex,
    required this.assets,
  });

  @override
  State<PhotoViewerDemo> createState() => _PhotoViewerDemoState();
}

class _PhotoViewerDemoState extends State<PhotoViewerDemo> {
  late final ValueNotifier<int> _currentPage = ValueNotifier<int>(
    widget.initialIndex,
  );
  late final SpacingPageController _controller = SpacingPageController(
    initialPage: widget.initialIndex,
    pageSpacing: 30,
  );

  @override
  void dispose() {
    _currentPage.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PhotoScaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<int>(
          valueListenable: _currentPage,
          builder: (context, value, child) => Text(
            '${value + 1}/${widget.assets.length}',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
      body: PhotoPageView(
        controller: _controller,
        itemCount: widget.assets.length,
        onPageChanged: (page) => _currentPage.value = page,
        itemBuilder: (context, index) {
          final asset = widget.assets[index];
          return PhotoView(
            child: Hero(
              tag: asset,
              transitionOnUserGestures: true,
              child: Center(child: Image.asset(asset, fit: BoxFit.contain)),
            ),
          );
        },
      ),
    );
  }
}

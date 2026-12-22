# photo_view_x

[![Pub](https://img.shields.io/pub/v/photo_view_x.svg?style=flat-square)](https://pub.dev/packages/photo_view_x)
[![Pub Points](https://img.shields.io/pub/points/photo_view_x?style=flat-square)](https://pub.dev/packages/photo_view_x/score)
[![Pub Likes](https://img.shields.io/pub/likes/photo_view_x?style=flat-square)](https://pub.dev/packages/photo_view_x)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg?style=flat-square)](./LICENSE)
[![support](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux%20%7C%20wasm-blue.svg?style=flat-square)](https://pub.dev/packages/photo_view_x)

A lightweight **Flutter photo and image viewer** for building fullscreen galleries with pinch-to-zoom, double-tap zoom, smooth panning, `Hero` transitions, and **WeChat / Telegram / iOS Photos-style swipe-down-to-dismiss** with a fading background. Built with zero `flutter/material.dart` dependency — works cleanly with Material, Cupertino, and custom widget trees across all 6 platforms and WASM.

## Preview

![Flutter photo_view_x image viewer gallery with pinch zoom and swipe-down-to-dismiss](https://raw.githubusercontent.com/meetleev/static_resources/main/photo_view_x/tited-fjhsw.gif)

[HD Preview](https://raw.githubusercontent.com/meetleev/static_resources/main/photo_view_x/73sji-xtzg8.gif)

## Features

- Pinch-to-zoom, double-tap zoom, and pan gestures with configurable `minScale` / `maxScale`.
- Smooth drag-down-to-dismiss gesture with scaling and fading background (`PhotoScaffold` + `DragGesturePageRouteBuilder`).
- Seamless `Hero` transitions across gallery and detail pages.
- Gallery paging with customizable inter-page spacing via `PhotoPageView` and `SpacingPageController`.
- Single-tap full-screen mode toggle that animates bars and switches background colors.
- Zero `flutter/material.dart` dependency inside `lib/` — works cleanly with Material, Cupertino, and custom widget trees.

## Getting started

Run:

```bash
flutter pub add photo_view_x
```

Or add it to your `pubspec.yaml`:

```yaml
dependencies:
  photo_view_x: ^0.2.0
```

## Usage

Push your viewer page with `DragGesturePageRouteBuilder` so the previous route stays visible while dragging down:

```dart
Navigator.of(context).push(
  DragGesturePageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) =>
        const MyPhotoViewerPage(),
  ),
);
```

Wrap `PhotoPageView` and `PhotoView` inside `PhotoScaffold`:

```dart
PhotoScaffold(
  appBar: AppBar(title: const Text('Gallery')),
  body: PhotoPageView(
    controller: SpacingPageController(initialPage: 0, pageSpacing: 24),
    itemCount: images.length,
    itemBuilder: (context, index) => PhotoView(
      minScale: 1.0,
      maxScale: 3.0,
      child: Hero(
        tag: images[index],
        transitionOnUserGestures: true,
        child: Center(child: Image.asset(images[index])),
      ),
    ),
  ),
);
```

See the full [example](./example/lib/main.dart).

## API Overview

| Widget / Class | Purpose | Key Parameters |
| --- | --- | --- |
| `PhotoView` | Interactive image wrapper supporting zoom, pan, tap, and drag-down-to-dismiss | `minScale`, `maxScale`, `tapEnabled`, `scaleEnabled`, `panEnabled`, `dismissThreshold`, `transformationController`, `onTap`, `onDismiss` |
| `PhotoScaffold` | Fullscreen-aware scaffold coordinating bar animations and fading background (wrap Material-only widgets like `IconButton`/`InkWell` in `Material` when needed) | `appBar` (`PreferredSizeWidget?`), `body`, `bottomSheet`, `extendBodyBehindAppBar`, `backgroundColor`, `fullScreenBackgroundColor` |
| `PhotoPageView` | Gallery pager coordinating horizontal/vertical swiping with zoomed `PhotoView` | `controller` (`SpacingPageController?`), `itemBuilder`, `itemCount`, `onPageChanged`, `scrollDirection`, `pageSnapping` |
| `SpacingPageController` | `ScrollController` for `PhotoPageView` with configurable inter-page spacing | `initialPage`, `pageSpacing`, `viewportFraction`, `keepPage` |
| `DragGesturePageRouteBuilder` | Non-opaque `PageRouteBuilder` keeping the previous route visible while dismissing | `pageBuilder`, `transitionsBuilder`, `transitionDuration`, `reverseTransitionDuration` |

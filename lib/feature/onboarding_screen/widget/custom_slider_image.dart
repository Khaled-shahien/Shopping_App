import 'dart:async';

import 'package:flutter/material.dart';

/// Photos that follow each other without an end.
class CustomSliderImage extends StatefulWidget {
  const CustomSliderImage({super.key});

  @override
  State<CustomSliderImage> createState() => _CustomSliderImageState();
}

class _CustomSliderImageState extends State<CustomSliderImage> {
  static const _photos = [
    'assets/onboarding1.jpg',
    'assets/onboarding2.jpg',
    'assets/onboarding3.jpg',
  ];

  /// Starts and ends with a copy of the opposite photo.
  static final _looped = [_photos.last, ..._photos, _photos.first];

  PageController? _controller;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final controller = _controller;
      if (controller == null || !controller.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      unawaited(
        controller.nextPage(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final photo in _photos) {
      unawaited(precacheImage(AssetImage(photo), context));
    }
    // A photo is as wide as a phone also on a tablet.
    final width = MediaQuery.sizeOf(context).width;
    final fraction = width > 600 ? 420 / width : 0.8;
    if (_controller?.viewportFraction == fraction) return;
    final old = _controller;
    _controller = PageController(initialPage: 1, viewportFraction: fraction);
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  /// When a copy comes to rest, jumps to the original, so that scrolling can
  /// go on both ways.
  bool _onScrollEnd(ScrollEndNotification notification) {
    final page = _controller!.page?.round();
    final target = switch (page) {
      0 => _photos.length,
      final p? when p == _photos.length + 1 => 1,
      _ => null,
    };
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller!.hasClients) _controller!.jumpToPage(target);
      });
    }
    return false;
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return ExcludeSemantics(
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _onScrollEnd,
        child: PageView.builder(
          controller: controller,
          itemCount: _looped.length,
          physics: const ClampingScrollPhysics(),
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.all(4),
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                final page = controller.position.haveDimensions
                    ? controller.page ?? 0
                    : 1.0;
                return Transform.scale(
                  scale: (1 - (page - index).abs() * 0.2).clamp(0.8, 1.0),
                  child: child,
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: SizedBox.expand(
                  child: Image.asset(_looped[index], fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

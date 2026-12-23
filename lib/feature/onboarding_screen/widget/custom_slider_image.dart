import 'dart:async';
import 'package:flutter/material.dart';

class CustomSliderImage extends StatefulWidget {
  const CustomSliderImage({super.key});

  @override
  State<CustomSliderImage> createState() => _CustomSliderImageState();
}

class _CustomSliderImageState extends State<CustomSliderImage> {
  final List<String> dataList = [
    'assets/onboarding1.jpg',
    'assets/onboarding2.jpg',
    'assets/onboarding3.jpg',
  ];

  late PageController pageController;
  Timer? autoScrollTimer;

  List<String> get loopedList {
    return [dataList.last, ...dataList, dataList.first];
  }

  @override
  void initState() {
    super.initState();

    pageController = PageController(initialPage: 1, viewportFraction: 0.8);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final img in dataList) {
        precacheImage(AssetImage(img), context);
      }
    });

    startAutoScroll();
  }

  void startAutoScroll() {
    autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !pageController.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  /// The list starts and ends with a copy of the opposite image. When a copy
  /// comes to rest, jump to the original so scrolling can go on both ways.
  bool _onScrollEnd(ScrollEndNotification notification) {
    final page = pageController.page?.round();
    final target = switch (page) {
      0 => dataList.length,
      final p? when p == dataList.length + 1 => 1,
      _ => null,
    };
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && pageController.hasClients) {
          pageController.jumpToPage(target);
        }
      });
    }
    return false;
  }

  @override
  void dispose() {
    autoScrollTimer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final sliderWidth = screenWidth;
    final sliderHeight = screenHeight * 0.6;

    return SizedBox(
      width: sliderWidth,
      height: sliderHeight,
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _onScrollEnd,
        child: PageView.builder(
          controller: pageController,
          itemCount: loopedList.length,
          physics: const ClampingScrollPhysics(),
          itemBuilder: (context, index) {
            return carouselView(index, sliderWidth, sliderHeight);
          },
        ),
      ),
    );
  }

  Widget carouselView(int index, double sliderWidth, double sliderHeight) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: AnimatedBuilder(
        animation: pageController,
        builder: (context, child) {
          double scale = 1.0;
          if (pageController.position.haveDimensions) {
            double page = pageController.page ?? 0.0;
            scale = (1 - ((page - index).abs() * 0.2)).clamp(0.8, 1.0);
          }
          return Transform.scale(
            scale: scale,
            child: Container(
              width: sliderWidth,
              height: sliderHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                image: DecorationImage(
                  image: AssetImage(loopedList[index]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

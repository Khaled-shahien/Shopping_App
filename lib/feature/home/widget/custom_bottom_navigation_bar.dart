import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/color_manager/color_manager.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChange;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTabChange,
  });

  static const _tabs = [
    (
      icon: CupertinoIcons.home,
      selectedIcon: CupertinoIcons.house_fill,
      label: 'Home',
    ),
    (
      icon: CupertinoIcons.heart,
      selectedIcon: CupertinoIcons.heart_fill,
      label: 'Favorites',
    ),
    (
      icon: CupertinoIcons.bell,
      selectedIcon: CupertinoIcons.bell_fill,
      label: 'Updates',
    ),
    (
      icon: CupertinoIcons.person,
      selectedIcon: CupertinoIcons.person_fill,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: ColorManager.primaryColorGradient,
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: NavigationBar(
            height: 68,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            indicatorColor: Colors.white24,
            selectedIndex: currentIndex,
            onDestinationSelected: onTabChange,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
            destinations: [
              for (final tab in _tabs)
                NavigationDestination(
                  icon: Icon(tab.icon, color: Colors.white),
                  selectedIcon: Icon(tab.selectedIcon, color: Colors.white),
                  label: tab.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

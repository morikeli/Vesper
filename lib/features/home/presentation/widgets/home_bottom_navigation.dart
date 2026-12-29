import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onChanged,
      destinations: const [
        NavigationDestination(
          icon: Icon(AppIcons.homeIcon),
          selectedIcon: Icon(AppIcons.homeIconFill),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(AppIcons.shortVideosIcon),
          selectedIcon: Icon(AppIcons.shortVideosIconFill),
          label: 'Shorts',
        ),
        NavigationDestination(
          icon: Icon(AppIcons.uploadIcon),
          selectedIcon: Icon(AppIcons.uploadIconFill),
          label: 'Upload',
        ),
        NavigationDestination(
          icon: Icon(AppIcons.userProfileIcon),
          selectedIcon: Icon(AppIcons.userProfileIconFill),
          label: 'Profile',
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/app_typography.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onSearch,
    required this.onNotifications,
  });

  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMarginSm,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(Icons.theaters_outlined, color: colors.onPrimary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Vesper',
            style: TextStyle(
              fontFamily: AppTypography.displayFont,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onSearch,
            tooltip: 'Search films and shorts',
            icon: const Icon(AppIcons.searchIcon),
          ),
          IconButton(
            onPressed: onNotifications,
            tooltip: 'Notifications',
            icon: const Icon(AppIcons.notificationsIcon),
          ),
        ],
      ),
    );
  }
}

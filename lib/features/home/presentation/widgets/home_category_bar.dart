import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_spacing.dart';

class HomeCategoryBar extends StatelessWidget {
  const HomeCategoryBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  static const categories = [
    (
      label: 'All',
      icon: AppIcons.allVideosIcon,
      selectedIcon: AppIcons.allVideosIconFill,
    ),
    (
      label: 'Shorts',
      icon: AppIcons.shortVideosIcon,
      selectedIcon: AppIcons.shortVideosIconFill,
    ),
    (
      label: 'Long-form',
      icon: AppIcons.longVideosIcon,
      selectedIcon: AppIcons.longVideosIconFill,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMarginSm),
      child: Row(
        children: categories.map((category) {
          final isSelected = selected == category.label;
          final contentColor = isSelected ? colors.onPrimary : colors.onSurface;

          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ChoiceChip(
              avatar: Icon(
                isSelected ? category.selectedIcon : category.icon,
                size: 18,
                color: contentColor,
              ),
              label: Text(category.label),
              selected: isSelected,
              selectedColor: colors.primary,
              showCheckmark: false,
              backgroundColor: colors.surfaceContainerHigh,
              labelStyle: TextStyle(color: contentColor),
              onSelected: (_) => onSelected(category.label),
            ),
          );
        }).toList(),
      ),
    );
  }
}

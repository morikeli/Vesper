import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_radius.dart';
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMarginSm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: categories.map((category) {
            final isSelected = selected == category.label;
            final contentColor = isSelected ? colors.primary : colors.onSurface;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Material(
                  color: isSelected ? colors.surface : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.regular),
                    side: BorderSide(
                      color: isSelected
                          ? colors.outlineVariant
                          : Colors.transparent,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.regular),
                    onTap: () => onSelected(category.label),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? category.selectedIcon : category.icon,
                            size: 16,
                            color: contentColor,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Text(
                              category.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: contentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

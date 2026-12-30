import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';

class UploadCategorySelector extends StatelessWidget {
  const UploadCategorySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String? selected;
  final ValueChanged<String> onChanged;

  static const categories = [
    'Documentary',
    'Cinematography',
    'Sound Design',
    'Essay',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: categories.map((category) {
            final isSelected = category == selected;

            return ChoiceChip(
              label: Text(category),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: colors.primary,
              backgroundColor: colors.surfaceContainerLowest,
              side: BorderSide(
                color: isSelected ? colors.primary : colors.outlineVariant,
              ),
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
              ),
              onSelected: (_) => onChanged(category),
            );
          }).toList(),
        ),
      ],
    );
  }
}

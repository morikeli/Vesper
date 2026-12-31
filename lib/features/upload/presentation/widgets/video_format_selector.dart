import 'package:flutter/material.dart';

import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../bloc/upload_state.dart';

class VideoFormatSelector extends StatelessWidget {
  const VideoFormatSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final VideoFormat selected;
  final ValueChanged<VideoFormat> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Video format', style: Theme.of(context).textTheme.labelMedium),

        const SizedBox(height: AppSpacing.sm),

        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              _FormatOption(
                label: 'Long-form (16:9)',
                icon: Icons.movie_outlined,
                selected: selected == VideoFormat.long,
                onTap: () => onChanged(VideoFormat.long),
              ),

              _FormatOption(
                label: 'Short (9:16)',
                icon: Icons.bolt_outlined,
                selected: selected == VideoFormat.shorts,
                onTap: () => onChanged(VideoFormat.shorts),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormatOption extends StatelessWidget {
  const _FormatOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Material(
        color: selected ? colors.surfaceContainerLowest : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.regular),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.regular),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.regular),
              border: Border.all(
                color: selected ? colors.outlineVariant : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),

                const SizedBox(width: AppSpacing.xs),

                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../bloc/upload_state.dart';

class VideoVisibilitySelector extends StatelessWidget {
  const VideoVisibilitySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final VideoVisibility selected;
  final ValueChanged<VideoVisibility> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Visibility', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: VideoVisibility.values.map((visibility) {
            final isSelected = visibility == selected;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: visibility == VideoVisibility.private
                      ? 0
                      : AppSpacing.sm,
                ),
                child: InkWell(
                  onTap: () => onChanged(visibility),
                  borderRadius: BorderRadius.circular(AppRadius.regular),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.regular),
                      border: Border.all(
                        color: isSelected
                            ? colors.primary
                            : colors.outlineVariant,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: isSelected ? colors.primary : colors.outline,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            _label(visibility),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _label(VideoVisibility visibility) {
    final value = visibility.name;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

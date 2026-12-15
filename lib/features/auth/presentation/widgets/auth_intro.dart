import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';

class AuthIntro extends StatelessWidget {
  const AuthIntro({
    required this.title,
    required this.description,
    super.key,
    this.eyebrow,
  });

  final String title;
  final String description;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!,
            style: textTheme.labelMedium?.copyWith(
              color: colors.secondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          title,
          style: textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          description,
          style: textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
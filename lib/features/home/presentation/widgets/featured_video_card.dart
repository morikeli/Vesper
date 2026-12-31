import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';
import '../../data/models/video_model.dart';
import 'video_feed_card.dart';

class FeaturedVideoCard extends StatelessWidget {
  const FeaturedVideoCard({
    super.key,
    required this.video,
    required this.onTap,
  });

  final VideoModel video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "TONIGHT'S PREMIERE",
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        VideoFeedCard(video: video, onTap: onTap, isFeatured: true),
      ],
    );
  }
}

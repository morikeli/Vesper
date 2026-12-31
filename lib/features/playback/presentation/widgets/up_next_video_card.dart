import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';
import '../../../home/data/models/video_model.dart';
import '../../../home/presentation/widgets/video_feed_card.dart';

class UpNextVideoCard extends StatelessWidget {
  const UpNextVideoCard({super.key, required this.video, required this.onTap});

  final VideoModel video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: VideoFeedCard(video: video, onTap: onTap),
    );
  }
}

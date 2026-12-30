import 'package:flutter/material.dart';
import 'package:vesper/features/home/data/models/video_model.dart';
import 'package:vesper/shared/widgets/loading/app_skeletonizer.dart';

class UpNextVideoCard extends StatelessWidget {
  const UpNextVideoCard({super.key, required this.video, required this.onTap});

  final VideoModel video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final viewsText = (video.formattedViews == '1') ? 'view' : 'views';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(video: video),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video.creatorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${video.formattedViews} $viewsText',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.video});

  final VideoModel video;

  @override
  Widget build(BuildContext context) {
    final url = video.thumbnailUrl?.trim();
    final colors = Theme.of(context).colorScheme;

    Widget placeholder() {
      return ColoredBox(
        color: colors.surfaceContainerHighest,
        child: const Center(child: Icon(Icons.play_circle_outline)),
      );
    }

    return SizedBox(
      width: 144,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url == null || url.isEmpty)
                placeholder()
              else
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return AppSkeletonizer(
                      enabled: true,
                      child: ColoredBox(color: colors.surfaceContainerHighest),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return placeholder();
                  },
                ),
              if (video.durationSeconds != null)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      video.formattedDuration,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

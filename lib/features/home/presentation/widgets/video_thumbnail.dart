import 'package:flutter/material.dart';

import '../../../../shared/widgets/loading/app_skeletonizer.dart';

class VideoThumbnail extends StatelessWidget {
  const VideoThumbnail({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final placeholder = ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: colors.onSurfaceVariant,
          size: 36,
        ),
      ),
    );

    if (url == null || url!.isEmpty) {
      return placeholder;
    }

    return Image.network(
      url!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return AppSkeletonizer(
          enabled: true,
          child: Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return placeholder;
      },
    );
  }
}

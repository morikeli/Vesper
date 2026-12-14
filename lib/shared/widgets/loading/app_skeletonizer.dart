import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../theme/app_motion.dart';

class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({
    required this.enabled,
    required this.child,
    super.key,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Skeletonizer(
      enabled: enabled,
      effect: ShimmerEffect(
        baseColor: colorScheme.surfaceContainerHighest,
        highlightColor: colorScheme.surface,
        duration: AppMotion.skeleton,
      ),
      child: child,
    );
  }
}
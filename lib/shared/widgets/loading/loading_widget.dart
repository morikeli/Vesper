import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

enum AppLoadingSize { small, medium, large, xl }

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = AppLoadingSize.medium,
    this.color,
  });

  final AppLoadingSize size;
  final Color? color;

  double get _size {
    return switch (size) {
      AppLoadingSize.small => 20,
      AppLoadingSize.medium => 32,
      AppLoadingSize.large => 48,
      AppLoadingSize.xl => 60,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Loading ...',
      liveRegion: true,
      child: LoadingAnimationWidget.horizontalRotatingDots(
        color: color ?? colorScheme.primary,
        size: _size,
      ),
    );
  }
}

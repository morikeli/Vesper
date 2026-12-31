import 'package:flutter/material.dart';

import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/loading/app_skeletonizer.dart';

class HomeScreenSkeleton extends StatelessWidget {
  const HomeScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeletonizer(
      enabled: true,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          _FeaturedVideoSkeleton(),
          SizedBox(height: AppSpacing.xl),
          _SectionHeaderSkeleton(),
          SizedBox(height: AppSpacing.lg),
          _ShortsSkeleton(),
          SizedBox(height: AppSpacing.xl),
          _SectionHeaderSkeleton(),
          SizedBox(height: AppSpacing.lg),
          _VideoCardSkeleton(),
          SizedBox(height: AppSpacing.xl),
          _VideoCardSkeleton(),
        ],
      ),
    );
  }
}

class _FeaturedVideoSkeleton extends StatelessWidget {
  const _FeaturedVideoSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    );
  }
}

class _SectionHeaderSkeleton extends StatelessWidget {
  const _SectionHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(width: 140, height: 24, color: Colors.grey);
  }
}

class _ShortsSkeleton extends StatelessWidget {
  const _ShortsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Row(
        children: List.generate(
          3,
          (index) => Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoCardSkeleton extends StatelessWidget {
  const _VideoCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(height: 18, width: double.infinity, color: Colors.grey),
        const SizedBox(height: AppSpacing.sm),
        Container(height: 14, width: 160, color: Colors.grey),
      ],
    );
  }
}

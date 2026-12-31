import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/loading/loading_widget.dart';
import '../../data/models/video_model.dart';
import 'shorts_grid_card.dart';

class ShortsGrid extends StatefulWidget {
  const ShortsGrid({
    super.key,
    required this.videos,
    required this.hasNext,
    required this.loadingMore,
    required this.onVideoTap,
    required this.onLoadMore,
    required this.onRefresh,
    this.error,
  });

  final List<VideoModel> videos;
  final bool hasNext;
  final bool loadingMore;
  final String? error;

  final ValueChanged<VideoModel> onVideoTap;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;

  @override
  State<ShortsGrid> createState() => _ShortsGridState();
}

class _ShortsGridState extends State<ShortsGrid> {
  final ScrollController _controller = ScrollController();

  bool _requestScheduled = false;

  static const double _loadMoreThreshold = 400;

  @override
  void initState() {
    super.initState();

    _controller.addListener(_onScroll);
    _scheduleLoadCheck();
  }

  @override
  void didUpdateWidget(covariant ShortsGrid oldWidget) {
    super.didUpdateWidget(oldWidget);

    _scheduleLoadCheck();
  }

  void _onScroll() {
    _checkForMore();
  }

  void _scheduleLoadCheck() {
    if (_requestScheduled) return;

    _requestScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestScheduled = false;

      if (!mounted) return;

      _checkForMore();
    });
  }

  void _checkForMore() {
    if (!_controller.hasClients) return;

    final position = _controller.position;

    if (!position.hasContentDimensions) return;

    if (!widget.hasNext || widget.loadingMore || widget.error != null) {
      return;
    }

    if (position.extentAfter <= _loadMoreThreshold) {
      widget.onLoadMore();
    }
  }

  int _columnCount(double width) {
    if (width < 600) return 2;
    if (width < 800) return 3;
    if (width < 1100) return 4;
    if (width < 1400) return 5;

    return 6;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnCount(constraints.maxWidth);

        const horizontalPadding = AppSpacing.pageMarginSm;
        const spacing = AppSpacing.md;

        final availableWidth =
            constraints.maxWidth -
            (horizontalPadding * 2) -
            (spacing * (columns - 1));

        final cardWidth = availableWidth / columns;

        // 9:16 thumbnail plus space for the title and view count.
        final cardHeight = (cardWidth * 16 / 9) + 76;

        return RefreshIndicator.adaptive(
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            controller: _controller,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (widget.videos.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: AppSpacing.lg,
                      mainAxisExtent: cardHeight,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final video = widget.videos[index];

                      return ShortsGridCard(
                        key: ValueKey(video.id),
                        video: video,
                        onTap: () => widget.onVideoTap(video),
                      );
                    }, childCount: widget.videos.length),
                  ),
                ),

              if (widget.videos.isEmpty &&
                  !widget.loadingMore &&
                  !widget.hasNext &&
                  widget.error == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No shorts available yet.')),
                ),

              if (widget.loadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: AppLoadingIndicator()),
                  ),
                ),

              if (widget.error != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        Text(widget.error!, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.sm),
                        FilledButton(
                          onPressed: widget.onLoadMore,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.section),
              ),
            ],
          ),
        );
      },
    );
  }
}

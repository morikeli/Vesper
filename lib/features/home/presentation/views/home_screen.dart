import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/features/playback/domain/repositories/playback_repository.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/loading/loading_widget.dart';
import '../../../playback/presentation/views/shorts_player_screen.dart';
import '../../../playback/presentation/views/video_player_screen.dart';
import '../../data/models/video_model.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/featured_video_card.dart';
import '../widgets/home_bottom_navigation.dart';
import '../widgets/home_category_bar.dart';
import '../widgets/home_header.dart';
import '../widgets/home_screen_skeleton.dart';
import '../widgets/home_section_header.dart';
import '../widgets/shorts_grid.dart';
import '../widgets/shorts_video_card.dart';
import '../widgets/video_feed_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.videoPlaybackRepo,
    required this.userId,
  });

  final PlaybackRepository videoPlaybackRepo;
  final String userId;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  int _navigationIndex = 0;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final bloc = context.read<HomeBloc>();
    final state = bloc.state;

    // The Shorts grid manages its own pagination.
    if (state.category == 'Shorts') return;

    if (state.loadingMore || !state.hasNext) return;

    if (_scrollController.position.extentAfter <= 300) {
      bloc.add(const HomeNextPageRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openVideo(VideoModel video) {
    final state = context.read<HomeBloc>().state;

    if (video.isShort) {
      final shorts = state.shorts;

      final index = shorts.indexWhere((item) => item.id == video.id);

      if (index < 0) return;

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ShortsPlayerScreen(
            videos: shorts,
            initialIndex: index,
            repository: widget.videoPlaybackRepo,
          ),
        ),
      );

      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerScreen(
          video: video,
          upNext: state.longVideos,
          repository: widget.videoPlaybackRepo,
        ),
      ),
    );
  }

  Future<void> _openUploadScreen() async {
    final uploaded = await Navigator.of(
      context,
    ).pushNamed<bool>(AppRoutes.uploadVideo, arguments: widget.userId);

    if (!mounted) return;

    if (uploaded == true) {
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
  }

  void _changeNavigation(int index) {
    if (index == 0 || index == 1) {
      setState(() => _navigationIndex = index);

      context.read<HomeBloc>().add(
        HomeCategoryChanged(index == 1 ? 'Shorts' : 'All'),
      );

      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }

      return;
    }

    if (index == 2) {
      _openUploadScreen();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This screen is not available yet.')),
    );
  }

  Future<void> _refreshFeed() async {
    final bloc = context.read<HomeBloc>();

    final completed = bloc.stream.firstWhere(
      (state) =>
          state.status == HomeStatus.success ||
          state.status == HomeStatus.failure,
    );

    bloc.add(const HomeRefreshed());

    await completed;
  }

  void _loadMoreShorts() {
    final bloc = context.read<HomeBloc>();
    final state = bloc.state;

    if (!state.hasNext ||
        state.loadingMore ||
        state.status != HomeStatus.success) {
      return;
    }

    bloc.add(const HomeNextPageRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: _navigationIndex,
        onChanged: _changeNavigation,
      ),
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return Column(
              children: [
                HomeHeader(
                  onSearch: () {
                    // TODO: Implement search when supported by the API.
                  },
                  onNotifications: () {
                    // TODO: Implement the notifications screen.
                  },
                ),

                const SizedBox(height: AppSpacing.sm),

                HomeCategoryBar(
                  selected: state.category,
                  onSelected: (category) {
                    context.read<HomeBloc>().add(HomeCategoryChanged(category));

                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                Expanded(child: _buildContent(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, HomeState state) {
    if (state.status == HomeStatus.initial ||
        state.status == HomeStatus.loading) {
      return const HomeScreenSkeleton();
    }

    if (state.status == HomeStatus.failure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.error ?? 'Something went wrong.'),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () {
                context.read<HomeBloc>().add(const HomeRefreshed());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Shorts category and bottom navigation Shorts tab.
    // Unlike the home section, this displays all loaded shorts.
    if (state.category == 'Shorts') {
      return ShortsGrid(
        key: const ValueKey('shorts-grid'),
        videos: state.shorts,
        hasNext: state.hasNext,
        loadingMore: state.loadingMore,
        error: state.error,
        onVideoTap: _openVideo,
        onLoadMore: _loadMoreShorts,
        onRefresh: _refreshFeed,
      );
    }

    // Keep the home screen's horizontal shorts section
    // limited to six videos.
    final shorts = state.shorts.take(6).toList();
    final longVideos = state.longVideos;
    final showShorts = state.category == 'All';
    final showLong = state.category == 'All' || state.category == 'Long-form';

    final featured = state.category == 'All' && longVideos.isNotEmpty
        ? longVideos.first
        : null;

    final feedVideos = showLong
        ? longVideos.where((video) => video.id != featured?.id).toList()
        : <VideoModel>[];

    return RefreshIndicator.adaptive(
      onRefresh: _refreshFeed,
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.section),
        children: [
          if (featured != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMarginSm,
              ),
              child: FeaturedVideoCard(
                video: featured,
                onTap: () => _openVideo(featured),
              ),
            ),

          // Existing horizontal shorts section.
          // Only six shorts are displayed.
          if (showShorts && shorts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.section),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.pageMarginSm),
              child: HomeSectionHeader(title: 'Shorts'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 320,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMarginSm,
                ),
                itemCount: shorts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final video = shorts[index];

                  return ShortVideoCard(
                    video: video,
                    onTap: () => _openVideo(video),
                  );
                },
              ),
            ),
          ],

          if (showLong && feedVideos.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.section),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.pageMarginSm),
              child: HomeSectionHeader(title: 'Long-form videos'),
            ),
            const SizedBox(height: AppSpacing.lg),
            ...feedVideos.map(
              (video) => Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.pageMarginSm,
                  right: AppSpacing.pageMarginSm,
                  bottom: AppSpacing.section,
                ),
                child: VideoFeedCard(
                  video: video,
                  onTap: () => _openVideo(video),
                ),
              ),
            ),
          ],

          if (state.videos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.section),
              child: Center(child: Text('No videos available yet.')),
            ),

          if (state.loadingMore)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: AppLoadingIndicator()),
            ),
        ],
      ),
    );
  }
}

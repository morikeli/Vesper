import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../home/data/models/video_model.dart';
import '../../../home/presentation/widgets/home_section_header.dart';
import '../../../../shared/theme/app_typography.dart';
import '../../domain/repositories/playback_repository.dart';
import '../widgets/playback_scope.dart';
import '../controllers/video_playback_coordinator.dart';
import '../widgets/up_next_video_card.dart';
import '../widgets/vesper_video_player.dart';
import '../widgets/video_action_bar.dart';
import '../widgets/video_creator_card.dart';
import '../widgets/video_comments_preview.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.video,
    required this.repository,
    this.upNext = const [],
  });

  final VideoModel video;
  final PlaybackRepository repository;
  final List<VideoModel> upNext;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late int _viewCount;
  late VideoModel _current;
  bool _showPlayer = true;
  final _coordinator = VideoPlaybackCoordinator();
  final _scroll = ScrollController();
  PipControls? _pipControls;

  @override
  void initState() {
    super.initState();
    _current = widget.video;
    _viewCount = _current.viewCount;
  }

  @override
  void dispose() {
    _coordinator.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _handlePipControlsChanged(PipControls? controls) {
    if (!mounted) return;
    setState(() => _pipControls = controls);
  }

  void _openNext(VideoModel video) {
    if (video.id == _current.id) return;
    _coordinator.switchPlayer(
      removePlayer: () {
        if (mounted) {
          setState(() {
            _showPlayer = false;
            // clear video controls to avoid displaying stale
            // controls for outgoing videos
            _pipControls = null;
          });
        }
      },
      showPlayer: () {
        if (!mounted) return;
        setState(() {
          _current = video;
          _viewCount = video.viewCount;
          _showPlayer = true;
        });
        if (_scroll.hasClients) _scroll.jumpTo(0);
      },
    );
  }

  String get _formattedViews {
    if (_viewCount >= 1_000_000) {
      return '${(_viewCount / 1_000_000).toStringAsFixed(1)}M';
    }

    if (_viewCount >= 1_000) {
      return '${(_viewCount / 1_000).toStringAsFixed(1)}K';
    }

    return '$_viewCount';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final videoId = _current.id;

    final viewsText = _viewCount == 1 ? 'view' : 'views';

    final metadata = [
      '$_formattedViews $viewsText',
      if (_current.formattedTimeAgo.isNotEmpty) _current.formattedTimeAgo,
    ].join(' · ');

    final upNext = widget.upNext
        .where((video) => !video.isShort && video.id != _current.id)
        .toList();

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: EdgeInsets.zero,
          children: [
            // Video player.
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Colors.black,
                    child: _showPlayer
                        ? PlaybackScope(
                            key: ValueKey(_current.id),
                            videoId: _current.id,
                            coordinator: _coordinator,
                            repository: widget.repository,
                            onViewRecorded: (count) {
                              if (!mounted || _current.id != videoId) {
                                return;
                              }
                              // update view count
                              setState(() => _viewCount = count);
                            },
                            onPipControlsChanged: _handlePipControlsChanged,
                          )
                        : const SizedBox.expand(),
                  ),

                  // Back button.
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _PlayerOverlayButton(
                      icon: AppIcons.previousScreenIcon,
                      tooltip: 'Back',
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),

                  // Picture-in-picture.
                  if (_pipControls?.isSupported == true)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _PlayerOverlayButton(
                        icon: AppIcons.pictureInPictureModeIcon,
                        tooltip: 'Picture-in-picture',
                        onPressed:
                            _pipControls!.isEntering || _pipControls!.isActive
                            ? null
                            : () async {
                                await _pipControls!.onPressed();
                              },
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMarginSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Video metadata.
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          'Premiere',
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        metadata,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Title.
                  Text(
                    _current.title,
                    style: TextStyle(
                      fontFamily: AppTypography.displayFont,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),

                  // Description.
                  if (_current.description != null &&
                      _current.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _current.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),

                  // Actions.
                  const VideoActionBar(likeCount: 'Like'),

                  const SizedBox(height: AppSpacing.lg),

                  // Creator.
                  VideoCreatorCard(creatorName: _current.creatorName),

                  const SizedBox(height: AppSpacing.lg),

                  // Comments.
                  const VideoCommentsPreview(commentCount: 0),

                  if (upNext.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),

                    const HomeSectionHeader(title: 'Up next'),

                    const SizedBox(height: AppSpacing.md),

                    for (final video in upNext)
                      UpNextVideoCard(
                        video: video,
                        onTap: () => _openNext(video),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerOverlayButton extends StatelessWidget {
  const _PlayerOverlayButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkContainerSurface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 20),
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:vesper/features/home/data/models/video_model.dart';
import 'package:vesper/shared/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../domain/repositories/playback_repository.dart';
import '../controllers/video_playback_coordinator.dart';
import '../physics/shorts_scroll_physics.dart';
import '../widgets/playback_scope.dart';
import '../widgets/vesper_video_player.dart';

/// [videos] must contain shorts only. The initial index is relative to that list.
class ShortsPlayerScreen extends StatefulWidget {
  const ShortsPlayerScreen({
    super.key,
    required this.videos,
    required this.repository,
    this.initialIndex = 0,
  });
  final List<VideoModel> videos;
  final PlaybackRepository repository;
  final int initialIndex;
  @override
  State<ShortsPlayerScreen> createState() => _ShortsPlayerScreenState();
}

class _ShortsPlayerScreenState extends State<ShortsPlayerScreen> {
  late final PageController _pages;
  late int _active;
  final _coordinator = VideoPlaybackCoordinator();
  PipControls? _pipControls;

  @override
  void initState() {
    super.initState();
    _active = widget.videos.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.videos.length - 1).toInt();
    _pages = PageController(initialPage: _active);
  }

  @override
  void dispose() {
    _coordinator.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _handlePipControlsChanged(PipControls? controls) {
    if (!mounted) return;

    setState(() {
      _pipControls = controls;
    });
  }

  Future<void> _move(int direction) async {
    if (!_pages.hasClients) return;

    final next = _active + direction;

    if (next < 0 || next >= widget.videos.length) {
      return;
    }

    await _pages.animateToPage(
      next,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOutCubic,
    );
  }

  void _unavailable() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('This action is not available yet.')),
  );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkSurface,
      body: widget.videos.isEmpty
          ? const Center(
              child: Text(
                'No shorts available',
                style: TextStyle(color: Colors.white),
              ),
            )
          : PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: widget.videos.length,
              onPageChanged: (index) {
                setState(() {
                  _active = index;
                  _pipControls = null;
                });
              },
              pageSnapping: false, // disable to use own snapping behaviour
              physics: ShortsScrollPhysics(),
              itemBuilder: (context, index) {
                final video = widget.videos[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (index == _active)
                      PlaybackScope(
                        key: ValueKey(video.id),
                        videoId: video.id,
                        repository: widget.repository,
                        coordinator: _coordinator,
                        isShort: true,
                        onPipControlsChanged: _handlePipControlsChanged,
                      ),

                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.sm,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Back',
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                                icon: const Icon(
                                  AppIcons.previousScreenIcon,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkSecondary,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: const Text(
                                  'Shorts',
                                  style: TextStyle(
                                    color: Color(0xFF532200),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              _arrow(
                                AppIcons.playPreviousShortIcon,
                                'Previous short',
                                index > 0 ? () => _move(-1) : null,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _arrow(
                                AppIcons.playNextShortIcon,
                                'Next short',
                                index < widget.videos.length - 1
                                    ? () => _move(1)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 36,
                      child: SafeArea(
                        top: false,
                        bottom: false,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.darkContainerSurface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor:
                                              AppColors.darkSurfaceVariant,
                                          child: Text(
                                            video.creatorName.isEmpty
                                                ? '?'
                                                : video.creatorName[0]
                                                      .toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            video.creatorName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.darkOnSurface,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: _unavailable,
                                          style: TextButton.styleFrom(
                                            backgroundColor:
                                                AppColors.darkPrimary,
                                            foregroundColor: const Color(
                                              0xFF680016,
                                            ),
                                            minimumSize: const Size(0, 30),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.md,
                                            ),
                                          ),
                                          child: const Text('Follow'),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      video.title,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.darkOnSurface,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (video.description?.isNotEmpty ??
                                        false) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        video.description!,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.darkOnSurfaceVariant,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _action(
                                  AppIcons.likeIcon,
                                  'Like',
                                  count: '19.4K',
                                ),
                                _action(
                                  AppIcons.commentIcon,
                                  'Comments',
                                  count: '312',
                                ),
                                _action(AppIcons.saveIcon, 'Save'),
                                _action(AppIcons.shareIcon, 'Share'),

                                // Picture-in-Picture
                                if (_pipControls?.isSupported == true)
                                  _pipAction(_pipControls!),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _arrow(IconData icon, String label, VoidCallback? onPressed) =>
      IconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: Icon(icon),
        color: AppColors.darkOnSurface,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.darkSurface,
          minimumSize: const Size(36, 36),
        ),
      );

  Widget _action(IconData icon, String label, {String? count}) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: label,
          onPressed: _unavailable,
          icon: Icon(icon),
          color: AppColors.darkOnSurface,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.darkSurface,
            shape: const CircleBorder(),
            side: const BorderSide(color: AppColors.darkOutlineVariant),
          ),
        ),
        if (count != null)
          Text(
            count,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
      ],
    ),
  );

  Widget _pipAction(PipControls controls) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Picture-in-picture',
          onPressed: controls.isEntering || controls.isActive
              ? null
              : () async {
                  await controls.onPressed();
                },
          icon: Icon(AppIcons.pictureInPictureModeIcon),
          color: AppColors.darkOnSurface,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.darkSurface,
            shape: const CircleBorder(),
            side: const BorderSide(color: AppColors.darkOutlineVariant),
          ),
        ),
        const Text('PiP', style: TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );
}

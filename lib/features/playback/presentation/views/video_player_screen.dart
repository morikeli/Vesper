import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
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
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(AppIcons.previousScreenIcon),
        ),
        centerTitle: true,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(_current.title, overflow: TextOverflow.ellipsis),
        ),
        actions: [
          if (_pipControls?.isSupported == true) _pipButton(_pipControls!),
        ],
      ),
      body: ListView(
        controller: _scroll,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: Colors.black,
              child: _showPlayer
                  ? PlaybackScope(
                      key: ValueKey(_current.id),
                      videoId: _current.id,
                      coordinator: _coordinator,
                      repository: widget.repository,
                      onViewRecorded: (count) {
                        if (!mounted || _current.id != videoId) return;

                        setState(() {
                          _viewCount = count;
                        });
                      },
                      onPipControlsChanged: _handlePipControlsChanged,
                    )
                  : const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMarginSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_current.title, style: text.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text('$_viewCount $viewsText', style: text.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                Text(_current.creatorName, style: text.titleMedium),
                if (_current.description != null &&
                    _current.description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(_current.description!, style: text.bodyMedium),
                ],
              ],
            ),
          ),
          if (widget.upNext.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMarginSm),
              child: Text('Up next', style: text.titleLarge),
            ),
            for (final item in widget.upNext.where(
              (v) => !v.isShort && v.id != _current.id,
            ))
              UpNextVideoCard(video: item, onTap: () => _openNext(item)),
          ],
        ],
      ),
    );
  }

  Widget _pipButton(PipControls controls) {
    return IconButton(
      tooltip: 'Picture-in-Picture',
      onPressed: controls.isEntering || controls.isActive
          ? null
          : () async {
              await controls.onPressed();
            },
      icon: Icon(AppIcons.pictureInPictureModeIcon),
    );
  }
}

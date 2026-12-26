import 'package:flutter/material.dart';
import 'package:vesper/features/home/data/models/video_model.dart';
import 'package:vesper/shared/theme/app_spacing.dart';
import '../../domain/repositories/playback_repository.dart';
import '../widgets/playback_scope.dart';
import '../widgets/up_next_video_card.dart';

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

  void _openNext(VideoModel video) {
    if (video.id == _current.id) return;
    _coordinator.switchPlayer(
      removePlayer: () {
        if (mounted) setState(() => _showPlayer = false);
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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Video')),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: Colors.black,
              child: PlaybackScope(
                key: ValueKey(widget.video.id),
                videoId: widget.video.id,
                repository: widget.repository,
                onViewRecorded: (count) {
                  if (!mounted) return;

                  setState(() {
                    _viewCount = count;
                  });
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.video.title, style: text.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text('$_viewCount views', style: text.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                Text(widget.video.creatorName, style: text.titleMedium),
                if (widget.video.description != null &&
                    widget.video.description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(widget.video.description!, style: text.bodyMedium),
                ],
              ],
            ),
          ),
          if (widget.upNext.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Text('Up next', style: text.titleLarge),
            ),
            for (final item in widget.upNext.where(
              (v) => !v.isShort && v.id != widget.video.id,
            ))
              UpNextVideoCard(
                video: item,
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => VideoPlayerScreen(
                        video: item,
                        repository: widget.repository,
                        upNext: widget.upNext
                            .where((v) => v.id != item.id)
                            .toList(),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

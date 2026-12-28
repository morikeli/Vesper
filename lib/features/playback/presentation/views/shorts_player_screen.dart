import 'package:flutter/material.dart';
import 'package:vesper/features/home/data/models/video_model.dart';
import '../../domain/repositories/playback_repository.dart';
import '../widgets/playback_scope.dart';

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
  @override
  void initState() {
    super.initState();
    _active = widget.initialIndex;
    _pages = PageController(initialPage: _active);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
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
              onPageChanged: (index) => setState(() => _active = index),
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
                        isShort: true,
                      ),
                    Positioned(
                      left: 16,
                      right: 64,
                      bottom: 0,
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video.creatorName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                video.title,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      child: SafeArea(
                        child: IconButton(
                          tooltip: 'Back',
                          color: Colors.white,
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).maybePop(),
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
    padding: const EdgeInsets.only(top: 8),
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
}

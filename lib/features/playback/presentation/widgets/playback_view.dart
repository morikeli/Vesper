import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/shared/widgets/app_button.dart';
import 'package:vesper/shared/widgets/loading/app_skeletonizer.dart';
import 'package:vesper/shared/theme/app_spacing.dart';
import '../../domain/repositories/playback_repository.dart';
import '../bloc/playback_bloc.dart';
import '../controllers/video_playback_coordinator.dart';
import '../bloc/playback_event.dart';
import '../bloc/playback_state.dart';
import 'vesper_video_player.dart';

class PlaybackView extends StatelessWidget {
  const PlaybackView({
    super.key,
    required this.videoId,
    required this.repository,
    required this.coordinator,
    this.isShort = false,
    this.onViewRecorded,
    this.onPipControlsChanged,
  });
  final String videoId;
  final bool isShort;
  final PlaybackRepository repository;
  final VideoPlaybackCoordinator coordinator;
  final ValueChanged<int>? onViewRecorded;
  final ValueChanged<PipControls?>? onPipControlsChanged;

  Future<void> _updateViewCount() async {
    try {
      final result = await repository.updateViewCount(videoId);

      onViewRecorded?.call(result.viewCount);
    } catch (error) {
      debugPrint('Failed to record video view: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaybackBloc, PlaybackState>(
      builder: (context, state) {
        void retry() =>
            context.read<PlaybackBloc>().add(PlaybackRequested(videoId));
        if (state is VideoIsReady) {
          return VesperVideoPlayer(
            key: ValueKey(state.playback.url),
            url: state.playback.url,
            coordinator: coordinator,
            isShort: isShort,
            onRetry: retry,
            onFirstPlay: _updateViewCount,
            showProgressBar: true,
            onPipControlsChanged: onPipControlsChanged,
          );
        }
        if (state is PlaybackFailure) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Retry', isExpanded: false, onPressed: retry),
              ],
            ),
          );
        }
        return const AppSkeletonizer(
          enabled: true,
          child: ColoredBox(color: Colors.grey),
        );
      },
    );
  }
}

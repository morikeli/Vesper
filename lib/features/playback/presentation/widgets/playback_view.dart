import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/shared/widgets/app_button.dart';
import 'package:vesper/shared/widgets/loading/app_skeletonizer.dart';
import '../bloc/playback_bloc.dart';
import '../bloc/playback_event.dart';
import '../bloc/playback_state.dart';
import 'vesper_video_player.dart';

class PlaybackView extends StatelessWidget {
  const PlaybackView({super.key, required this.videoId, this.isShort = false});
  final String videoId;
  final bool isShort;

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
            isShort: isShort,
            onRetry: retry,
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
                const SizedBox(height: 12),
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

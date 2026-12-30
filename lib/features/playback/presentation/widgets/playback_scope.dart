import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/playback_repository.dart';
import '../controllers/video_playback_coordinator.dart';
import '../bloc/playback_bloc.dart';
import '../bloc/playback_event.dart';
import 'playback_view.dart';
import 'vesper_video_player.dart';

class PlaybackScope extends StatelessWidget {
  const PlaybackScope({
    super.key,
    required this.videoId,
    required this.repository,
    required this.coordinator,
    this.isShort = false,
    this.onViewRecorded,
    this.onPipControlsChanged,
  });
  final String videoId;
  final PlaybackRepository repository;
  final VideoPlaybackCoordinator coordinator;
  final bool isShort;
  final ValueChanged<int>? onViewRecorded;
 final ValueChanged<PipControls?>? onPipControlsChanged;
 
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PlaybackBloc(repository: repository)..add(PlaybackRequested(videoId)),
      child: PlaybackView(
        videoId: videoId,
        isShort: isShort,
        repository: repository,
        coordinator: coordinator,
        onViewRecorded: onViewRecorded,
        onPipControlsChanged: onPipControlsChanged,
      ),
    );
  }
}

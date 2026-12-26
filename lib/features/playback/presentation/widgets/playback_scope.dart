import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/playback_repository.dart';
import '../bloc/playback_bloc.dart';
import '../bloc/playback_event.dart';
import 'playback_view.dart';

class PlaybackScope extends StatelessWidget {
  const PlaybackScope({
    super.key,
    required this.videoId,
    required this.repository,
    this.isShort = false,
  });
  final String videoId;
  final PlaybackRepository repository;
  final bool isShort;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PlaybackBloc(repository: repository)..add(PlaybackRequested(videoId)),
      child: PlaybackView(videoId: videoId, isShort: isShort),
    );
  }
}

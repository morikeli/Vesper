import 'package:equatable/equatable.dart';
import '../../data/models/playback_model.dart';

sealed class PlaybackState extends Equatable {
  const PlaybackState();
  @override
  List<Object?> get props => [];
}

class PlaybackInitial extends PlaybackState {
  const PlaybackInitial();
}

class VideoIsLoading extends PlaybackState {
  const VideoIsLoading();
}

class VideoIsReady extends PlaybackState {
  const VideoIsReady(this.playback);
  final PlaybackModel playback;
  @override
  List<Object?> get props => [playback];
}

class PlaybackFailure extends PlaybackState {
  const PlaybackFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

import 'package:equatable/equatable.dart';

sealed class PlaybackEvent extends Equatable {
  const PlaybackEvent();
  @override
  List<Object?> get props => [];
}

class PlaybackRequested extends PlaybackEvent {
  const PlaybackRequested(this.videoId);
  final String videoId;
  @override
  List<Object?> get props => [videoId];
}

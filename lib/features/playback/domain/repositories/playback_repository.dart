import '../../data/models/playback_model.dart';

abstract interface class PlaybackRepository {
  Future<PlaybackModel> getPlayback(String videoId);
}

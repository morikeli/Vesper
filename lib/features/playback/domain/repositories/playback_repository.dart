import 'package:vesper/features/playback/data/models/video_view_model.dart';

import '../../data/models/playback_model.dart';

abstract interface class PlaybackRepository {
  Future<PlaybackModel> getPlayback(String videoId);
  Future<VideoViewModel> updateViewCount(String videoId);
}

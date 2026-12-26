import 'package:vesper/features/playback/data/models/video_view_model.dart';

import '../../domain/repositories/playback_repository.dart';
import '../datasources/playback_remote_datasource.dart';
import '../models/playback_model.dart';

class PlaybackRepositoryImpl implements PlaybackRepository {
  const PlaybackRepositoryImpl({required this._datasource});
  final PlaybackRemoteDatasource _datasource;
  @override
  Future<PlaybackModel> getPlayback(String videoId) =>
      _datasource.getPlayback(videoId);

  @override
  Future<VideoViewModel> updateViewCount(String videoId) {
    return _datasource.recordView(videoId);
  }
}

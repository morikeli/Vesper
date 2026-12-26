import 'package:vesper/core/network/api_client.dart';
import '../models/playback_model.dart';

class PlaybackRemoteDatasource {
  const PlaybackRemoteDatasource(this._client);
  final ApiClient _client;

  Future<PlaybackModel> getPlayback(String videoId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/videos/$videoId/playback',
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty playback response');
    return PlaybackModel.fromJson(data);
  }
}

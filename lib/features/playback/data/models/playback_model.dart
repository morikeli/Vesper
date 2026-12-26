class PlaybackModel {
  const PlaybackModel({
    required this.videoId,
    required this.url,
    required this.expiresIn,
  });
  final String videoId;
  final String url;
  final int expiresIn;

  factory PlaybackModel.fromJson(Map<String, dynamic> json) {
    final url = json["playback_url"] as String;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != "https" || uri.host.isEmpty) {
      throw const FormatException("Invalid playback URL");
    }
    return PlaybackModel(
      videoId: json["video_id"] as String,
      url: url,
      expiresIn: json["expires_in"] as int,
    );
  }
}

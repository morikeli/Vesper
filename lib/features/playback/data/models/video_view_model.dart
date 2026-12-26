class VideoViewModel {
  const VideoViewModel({required this.videoId, required this.viewCount});

  final String videoId;
  final int viewCount;

  factory VideoViewModel.fromJson(Map<String, dynamic> json) {
    return VideoViewModel(
      videoId: json['video_id'] as String,
      viewCount: json['view_count'] as int,
    );
  }
}

class VideoUploadResponse {
  const VideoUploadResponse({
    required this.id,
    required this.uploadUrl,
    required this.originalKey,
    required this.expiresIn,
    required this.visibility,
  });

  final String id;
  final String uploadUrl;
  final String originalKey;
  final int expiresIn;
  final String visibility;

  factory VideoUploadResponse.fromJson(Map<String, dynamic> json) {
    return VideoUploadResponse(
      id: json["id"] as String,
      uploadUrl: json["upload_url"] as String,
      originalKey: json["original_key"] as String,
      expiresIn: json["expires_in"] as int,
      visibility: json["visibility"] as String,
    );
  }
}

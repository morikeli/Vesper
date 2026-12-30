class VideoUploadRequest {
  const VideoUploadRequest({
    required this.title,
    required this.fileName,
    required this.contentType,
    required this.visibility,
    this.description,
  });

  final String title;
  final String? description;
  final String fileName;
  final String contentType;
  final String visibility;

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "description": description,
      "file_name": fileName,
      "content_type": contentType,
      "visibility": visibility,
    };
  }
}

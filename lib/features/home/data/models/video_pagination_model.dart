import "video_model.dart";

class VideoPaginationModel {
  const VideoPaginationModel({
    required this.videos,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  final List<VideoModel> videos;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  factory VideoPaginationModel.fromJson(Map<String, dynamic> json) {
    return VideoPaginationModel(
      videos: (json["videos"] as List<dynamic>)
          .map((item) => VideoModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: json["total"] as int,
      page: json["page"] as int,
      pageSize: json["page_size"] as int,
      totalPages: json["total_pages"] as int,
      hasNext: json["has_next"] as bool,
      hasPrevious: json["has_previous"] as bool,
    );
  }
}

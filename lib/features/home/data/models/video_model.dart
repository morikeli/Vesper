class VideoModel {
  const VideoModel({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.title,
    required this.videoType,
    required this.viewCount,
    required this.status,
    required this.visibility,
    this.description,
    this.durationSeconds,
    this.thumbnailUrl,
    this.createdAt,
  });

  final String id;
  final String creatorId;
  final String creatorName;
  final String title;
  final String videoType;
  final String status;
  final String visibility;

  final String? description;
  final double? durationSeconds;
  final int viewCount;
  final String? thumbnailUrl;
  final DateTime? createdAt;

  bool get isShort => videoType == "shorts";

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json["id"] as String,
      creatorId: json["creator_id"] as String,
      creatorName: json["creator_name"] as String,
      title: json["title"] as String,
      description: json["description"] as String?,
      videoType: json["video_type"] as String,
      durationSeconds: (json["duration_seconds"] as num?)?.toDouble(),
      viewCount: json["view_count"] as int,
      status: json["status"] as String,
      visibility: json["visibility"] as String,
      thumbnailUrl: json["thumbnail_url"] as String?,
      createdAt: json["created_at"] == null
          ? null
          : DateTime.tryParse(json["created_at"] as String),
    );
  }

  String get formattedDuration {
    final seconds = durationSeconds?.round() ?? 0;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remaining = seconds % 60;

    final mm = minutes.toString().padLeft(2, "0");
    final ss = remaining.toString().padLeft(2, "0");

    return hours > 0 ? "$hours:$mm:$ss" : "$minutes:$ss";
  }

  String get formattedViews {
    if (viewCount >= 1_000_000) {
      return "${(viewCount / 1_000_000).toStringAsFixed(1)}M";
    }

    if (viewCount >= 1_000) {
      return "${(viewCount / 1_000).toStringAsFixed(1)}K";
    }

    return "$viewCount";
  }

  String get formattedTimeAgo {
    if (createdAt == null) return '';

    final difference = DateTime.now().difference(createdAt!.toLocal());

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }

    if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    }

    if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    }

    if (difference.inDays < 365) {
      final months = difference.inDays ~/ 30;
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    }

    final years = difference.inDays ~/ 365;
    return '$years ${years == 1 ? 'year' : 'years'} ago';
  }

  String get formattedMetadata {
    final views =
        '$formattedViews '
        '${viewCount == 1 ? 'view' : 'views'}';

    final time = formattedTimeAgo;

    return time.isEmpty ? views : '$views · $time';
  }
}

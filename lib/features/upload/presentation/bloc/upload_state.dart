import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

enum VideoFormat { long, shorts }

enum VideoVisibility { public, unlisted, private }

enum UploadStatus {
  initial,
  selecting,
  uploading,
  success,
  failure,
  draftSaved,
  draftRestored,
}

class UploadState extends Equatable {
  const UploadState({
    this.video,
    this.title = '',
    this.description = '',
    this.format = VideoFormat.long,
    this.category,
    this.visibility = VideoVisibility.public,
    this.status = UploadStatus.initial,
    this.progress = 0,
    this.errorMessage,
  });

  final PlatformFile? video;

  final String title;
  final String description;
  final VideoFormat format;
  final String? category;
  final VideoVisibility visibility;

  final UploadStatus status;
  final double progress;
  final String? errorMessage;

  bool get isUploading => status == UploadStatus.uploading;

  bool get isSelecting => status == UploadStatus.selecting;

  bool get canSubmit =>
      video?.path != null &&
      title.trim().isNotEmpty &&
      title.trim().length <= 255 &&
      !isUploading &&
      !isSelecting;

  UploadState copyWith({
    PlatformFile? video,
    bool removeVideo = false,
    String? title,
    String? description,
    VideoFormat? format,
    String? category,
    VideoVisibility? visibility,
    UploadStatus? status,
    double? progress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UploadState(
      video: removeVideo ? null : video ?? this.video,
      title: title ?? this.title,
      description: description ?? this.description,
      format: format ?? this.format,
      category: category ?? this.category,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    video,
    title,
    description,
    format,
    category,
    visibility,
    status,
    progress,
    errorMessage,
  ];
}

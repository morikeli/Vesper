import 'package:equatable/equatable.dart';

import '../../data/models/video_model.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.videos = const [],
    this.category = 'All',
    this.page = 1,
    this.hasNext = false,
    this.loadingMore = false,
    this.error,
  });

  final HomeStatus status;
  final List<VideoModel> videos;
  final String category;
  final int page;
  final bool hasNext;
  final bool loadingMore;
  final String? error;

  List<VideoModel> get shorts =>
      videos.where((video) => video.isShort).toList();

  List<VideoModel> get longVideos =>
      videos.where((video) => !video.isShort).toList();

  HomeState copyWith({
    HomeStatus? status,
    List<VideoModel>? videos,
    String? category,
    int? page,
    bool? hasNext,
    bool? loadingMore,
    String? error,
  }) {
    return HomeState(
      status: status ?? this.status,
      videos: videos ?? this.videos,
      category: category ?? this.category,
      page: page ?? this.page,
      hasNext: hasNext ?? this.hasNext,
      loadingMore: loadingMore ?? this.loadingMore,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    status,
    videos,
    category,
    page,
    hasNext,
    loadingMore,
    error,
  ];
}

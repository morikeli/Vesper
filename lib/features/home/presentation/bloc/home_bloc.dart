import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required HomeRepository homeRepository})
    : _repository = homeRepository,
      super(const HomeState()) {
    on<FeedIsLoading>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeNextPageRequested>(_onNextPageRequested);
    on<HomeCategoryChanged>(_onCategoryChanged);
  }

  final HomeRepository _repository;

  Future<void> _onStarted(FeedIsLoading event, Emitter<HomeState> emit) async {
    if (state.status != HomeStatus.initial) return;

    await _loadFirstPage(emit);
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));

    try {
      final result = await _repository.getVideos(page: 1, pageSize: 20);

      emit(
        state.copyWith(
          status: HomeStatus.success,
          videos: result.videos,
          page: result.page,
          hasNext: result.hasNext,
          loadingMore: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          error: 'Unable to load videos. Please try again.',
        ),
      );
    }
  }

  Future<void> _onNextPageRequested(
    HomeNextPageRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (!state.hasNext ||
        state.loadingMore ||
        state.status != HomeStatus.success) {
      return;
    }

    final nextPage = state.page + 1;

    emit(state.copyWith(loadingMore: true));

    try {
      final result = await _repository.getVideos(page: nextPage, pageSize: 20);

      final existingIds = state.videos.map((video) => video.id).toSet();

      final newVideos = result.videos.where(
        (video) => existingIds.add(video.id),
      );

      emit(
        state.copyWith(
          videos: [...state.videos, ...newVideos],
          page: result.page,
          hasNext: result.hasNext,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loadingMore: false,
          error: 'Unable to load more videos.',
        ),
      );
    }
  }

  // Don't clear pagination error when switching category
  void _onCategoryChanged(HomeCategoryChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(category: event.category, error: state.error));
  }
}

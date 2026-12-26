import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/playback_repository.dart';
import 'playback_event.dart';
import 'playback_state.dart';

class PlaybackBloc extends Bloc<PlaybackEvent, PlaybackState> {
  PlaybackBloc({required PlaybackRepository repository})
    : _repository = repository,
      super(const PlaybackInitial()) {
    on<PlaybackRequested>(_onRequested);
  }
  final PlaybackRepository _repository;

  Future<void> _onRequested(
    PlaybackRequested event,
    Emitter<PlaybackState> emit,
  ) async {
    if (state is VideoIsLoading) return;
    emit(const VideoIsLoading());
    try {
      final playback = await _repository.getPlayback(event.videoId);
      emit(VideoIsReady(playback));
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      emit(
        PlaybackFailure(
          code == 401
              ? 'Please sign in again to play this video.'
              : code == 403
              ? 'You do not have access to this video.'
              : 'Unable to load video. Please try again.',
        ),
      );
    } catch (_) {
      emit(const PlaybackFailure('Unable to load video. Please try again.'));
    }
  }
}

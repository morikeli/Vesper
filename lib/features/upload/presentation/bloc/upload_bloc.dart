import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/video_upload_request.dart';
import '../../domain/repositories/upload_repository.dart';

import 'upload_event.dart';
import 'upload_state.dart';

class UploadBloc extends Bloc<UploadEvent, UploadState> {
  UploadBloc({required UploadRepository uploadRepository})
    : _uploadRepository = uploadRepository,
      super(const UploadState()) {
    on<UploadVideoSelected>(_onVideoSelected);
    on<UploadVideoRemoved>(_onVideoRemoved);

    on<UploadTitleChanged>(_onTitleChanged);
    on<UploadDescriptionChanged>(_onDescriptionChanged);
    on<UploadFormatChanged>(_onFormatChanged);
    on<UploadCategoryChanged>(_onCategoryChanged);
    on<UploadVisibilityChanged>(_onVisibilityChanged);

    on<UploadDraftSaved>(_onDraftSaved);
    on<UploadDraftRestored>(_onDraftRestored);

    on<UploadSubmitted>(_onSubmitted);
    on<UploadRetried>(_onRetried);
    on<UploadFormReset>(_onFormReset);
  }

  final UploadRepository _uploadRepository;

  bool get _isBusy => state.isUploading || state.isSelecting;

  String? _contentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    return switch (extension) {
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'mkv' => 'video/x-matroska',
      _ => null,
    };
  }

  // --------------------------------------------------
  // Video selection
  // --------------------------------------------------

  Future<void> _onVideoSelected(
    UploadVideoSelected event,
    Emitter<UploadState> emit,
  ) async {
    if (_isBusy) return;

    emit(state.copyWith(status: UploadStatus.selecting, clearError: true));

    try {
      final video = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['mp4', 'mov', 'mkv'],
      );

      if (video == null) {
        emit(state.copyWith(status: UploadStatus.initial));

        return;
      }

      if (video.path == null) {
        emit(
          state.copyWith(
            status: UploadStatus.failure,
            errorMessage: 'Unable to access the selected video.',
          ),
        );

        return;
      }

      if (_contentType(video.name) == null) {
        emit(
          state.copyWith(
            status: UploadStatus.failure,
            errorMessage: 'Select an MP4, MOV or MKV video.',
          ),
        );

        return;
      }

      emit(
        state.copyWith(
          video: video,
          status: UploadStatus.initial,
          progress: 0,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Unable to select the video.',
        ),
      );
    }
  }

  void _onVideoRemoved(UploadVideoRemoved event, Emitter<UploadState> emit) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        removeVideo: true,
        status: UploadStatus.initial,
        progress: 0,
        clearError: true,
      ),
    );
  }

  // --------------------------------------------------
  // Form fields
  // --------------------------------------------------

  void _onTitleChanged(UploadTitleChanged event, Emitter<UploadState> emit) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        title: event.title,
        status: UploadStatus.initial,
        clearError: true,
      ),
    );
  }

  void _onDescriptionChanged(
    UploadDescriptionChanged event,
    Emitter<UploadState> emit,
  ) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        description: event.description,
        status: UploadStatus.initial,
        clearError: true,
      ),
    );
  }

  void _onFormatChanged(UploadFormatChanged event, Emitter<UploadState> emit) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        format: event.format,
        status: UploadStatus.initial,
        clearError: true,
      ),
    );
  }

  void _onCategoryChanged(
    UploadCategoryChanged event,
    Emitter<UploadState> emit,
  ) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        category: event.category,
        status: UploadStatus.initial,
        clearError: true,
      ),
    );
  }

  void _onVisibilityChanged(
    UploadVisibilityChanged event,
    Emitter<UploadState> emit,
  ) {
    if (_isBusy) return;

    emit(
      state.copyWith(
        visibility: event.visibility,
        status: UploadStatus.initial,
        clearError: true,
      ),
    );
  }

  // --------------------------------------------------
  // Draft management
  // --------------------------------------------------

  Future<void> _onDraftSaved(
    UploadDraftSaved event,
    Emitter<UploadState> emit,
  ) async {
    if (_isBusy) return;

    final draft = {
      'title': state.title,
      'description': state.description,
      'format': state.format.name,
      'category': state.category,
      'visibility': state.visibility.name,
    };

    try {
      await _uploadRepository.saveDraft(draft);

      emit(state.copyWith(status: UploadStatus.draftSaved, clearError: true));
    } catch (_) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Unable to save the draft.',
        ),
      );
    }
  }

  Future<void> _onDraftRestored(
    UploadDraftRestored event,
    Emitter<UploadState> emit,
  ) async {
    if (_isBusy) return;

    try {
      final draft = await _uploadRepository.loadDraft();

      if (draft == null) return;

      emit(
        state.copyWith(
          title: draft['title'] as String? ?? '',
          description: draft['description'] as String? ?? '',
          format: VideoFormat.values.firstWhere(
            (value) => value.name == draft['format'],
            orElse: () => VideoFormat.long,
          ),
          category: draft['category'] as String?,
          visibility: VideoVisibility.values.firstWhere(
            (value) => value.name == draft['visibility'],
            orElse: () => VideoVisibility.public,
          ),
          status: UploadStatus.draftRestored,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Unable to restore the draft.',
        ),
      );
    }
  }

  // --------------------------------------------------
  // Video upload
  // --------------------------------------------------

  Future<void> _onSubmitted(
    UploadSubmitted event,
    Emitter<UploadState> emit,
  ) async {
    await _uploadVideo(emit);
  }

  Future<void> _onRetried(
    UploadRetried event,
    Emitter<UploadState> emit,
  ) async {
    if (state.status != UploadStatus.failure) return;

    await _uploadVideo(emit);
  }

  Future<void> _uploadVideo(Emitter<UploadState> emit) async {
    if (_isBusy) return;

    if (!state.canSubmit) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Select a video and enter a valid title.',
        ),
      );

      return;
    }

    final form = state;
    final video = form.video!;

    final contentType = _contentType(video.name);

    if (contentType == null) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Unsupported video format.',
        ),
      );

      return;
    }

    final request = VideoUploadRequest(
      title: form.title.trim(),
      description: form.description.trim(),
      fileName: video.name,
      contentType: contentType,
      visibility: form.visibility.name,
    );

    emit(
      form.copyWith(
        status: UploadStatus.uploading,
        progress: 0,
        clearError: true,
      ),
    );

    try {
      await _uploadRepository.uploadVideo(
        file: File(video.path!),
        request: request,
        onProgress: (sent, total) {
          if (emit.isDone || total <= 0) return;

          final progress = (sent / total).clamp(0.0, 1.0).toDouble();

          emit(state.copyWith(progress: progress));
        },
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: UploadStatus.failure,
          errorMessage: 'Video upload failed. Please try again.',
        ),
      );

      return;
    }

    // The upload has succeeded. A draft cleanup failure
    // should not mark the video upload as failed.
    try {
      await _uploadRepository.clearDraft();
    } catch (_) {
      // Draft cleanup can be retried later.
    }

    if (emit.isDone) return;

    emit(
      state.copyWith(
        status: UploadStatus.success,
        progress: 1,
        clearError: true,
      ),
    );
  }

  // --------------------------------------------------
  // Reset
  // --------------------------------------------------

  void _onFormReset(UploadFormReset event, Emitter<UploadState> emit) {
    if (_isBusy) return;

    emit(const UploadState());
  }
}

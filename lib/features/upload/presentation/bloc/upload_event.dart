import 'package:equatable/equatable.dart';

import 'upload_state.dart';

sealed class UploadEvent extends Equatable {
  const UploadEvent();

  @override
  List<Object?> get props => [];
}

final class UploadVideoSelected extends UploadEvent {
  const UploadVideoSelected();
}

final class UploadVideoRemoved extends UploadEvent {
  const UploadVideoRemoved();
}

final class UploadTitleChanged extends UploadEvent {
  const UploadTitleChanged(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class UploadDescriptionChanged extends UploadEvent {
  const UploadDescriptionChanged(this.description);

  final String description;

  @override
  List<Object?> get props => [description];
}

final class UploadFormatChanged extends UploadEvent {
  const UploadFormatChanged(this.format);

  final VideoFormat format;

  @override
  List<Object?> get props => [format];
}

final class UploadCategoryChanged extends UploadEvent {
  const UploadCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

final class UploadVisibilityChanged extends UploadEvent {
  const UploadVisibilityChanged(this.visibility);

  final VideoVisibility visibility;

  @override
  List<Object?> get props => [visibility];
}

final class UploadDraftSaved extends UploadEvent {
  const UploadDraftSaved();
}

final class UploadDraftRestored extends UploadEvent {
  const UploadDraftRestored();
}

final class UploadSubmitted extends UploadEvent {
  const UploadSubmitted();
}

final class UploadRetried extends UploadEvent {
  const UploadRetried();
}

final class UploadFormReset extends UploadEvent {
  const UploadFormReset();
}

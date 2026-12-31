import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';

import '../bloc/upload_bloc.dart';
import '../bloc/upload_event.dart';
import '../bloc/upload_state.dart';

import '../widgets/video_category_selector.dart';
import '../widgets/video_format_selector.dart';
import '../widgets/video_file_picker.dart';
import '../widgets/video_visibility_selector.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  final _titleController = TextEditingController();

  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    context.read<UploadBloc>().add(const UploadDraftRestored());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _pickVideo() {
    context.read<UploadBloc>().add(const UploadVideoSelected());
  }

  void _saveDraft() {
    FocusScope.of(context).unfocus();

    context.read<UploadBloc>().add(const UploadDraftSaved());
  }

  void _publish() {
    FocusScope.of(context).unfocus();

    context.read<UploadBloc>().add(const UploadSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return BlocConsumer<UploadBloc, UploadState>(
      listenWhen: (previous, current) => previous.status != current.status,

      listener: (context, state) {
        if (state.status == UploadStatus.draftRestored) {
          _titleController.text = state.title;

          _descriptionController.text = state.description;
        }

        if (state.status == UploadStatus.draftSaved) {
          _showMessage('Draft metadata saved on this device.');
        }

        if (state.status == UploadStatus.failure) {
          _showMessage(state.errorMessage ?? 'Upload failed.');
        }

        if (state.status == UploadStatus.success) {
          _showMessage(
            'Video uploaded successfully. '
            'Processing will begin shortly.',
          );

          Navigator.of(context).pop(true);
        }
      },

      builder: (context, state) {
        final isBusy = state.isUploading || state.isSelecting;

        return PopScope(
          canPop: !state.isUploading,

          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: state.isUploading
                    ? null
                    : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
              ),

              title: Text('Upload video', style: text.headlineMedium),

              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.pageMarginSm),
                  child: Center(
                    child: Text(
                      state.status == UploadStatus.draftSaved
                          ? 'Draft saved'
                          : 'Draft',
                      style: text.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            body: SafeArea(
              top: false,

              child: AbsorbPointer(
                absorbing: isBusy,

                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.pageMarginMd),

                  children: [
                    VideoFormatSelector(
                      selected: state.format,
                      onChanged: (value) {
                        context.read<UploadBloc>().add(
                          UploadFormatChanged(value),
                        );
                      },
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    UploadVideoFilePicker(
                      format: state.format,
                      file: state.video,
                      onPick: _pickVideo,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    Text('Title', style: text.labelMedium),

                    const SizedBox(height: AppSpacing.xs),

                    TextField(
                      controller: _titleController,
                      maxLength: 255,
                      onChanged: (value) {
                        context.read<UploadBloc>().add(
                          UploadTitleChanged(value),
                        );
                      },
                      decoration: const InputDecoration(
                        hintText: 'Enter video title',
                        counterText: '',
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    Text('Description', style: text.labelMedium),

                    const SizedBox(height: AppSpacing.xs),

                    TextField(
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 5,
                      onChanged: (value) {
                        context.read<UploadBloc>().add(
                          UploadDescriptionChanged(value),
                        );
                      },
                      decoration: const InputDecoration(
                        hintText: 'Describe your video',
                        alignLabelWithHint: true,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    UploadCategorySelector(
                      selected: state.category,
                      onChanged: (value) {
                        context.read<UploadBloc>().add(
                          UploadCategoryChanged(value),
                        );
                      },
                    ),

                    const SizedBox(height: AppSpacing.md),

                    VideoVisibilitySelector(
                      selected: state.visibility,
                      onChanged: (value) {
                        context.read<UploadBloc>().add(
                          UploadVisibilityChanged(value),
                        );
                      },
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    if (state.isUploading) ...[
                      LinearProgressIndicator(value: state.progress),

                      const SizedBox(height: AppSpacing.sm),

                      Text(
                        'Uploading '
                        '${(state.progress * 100).toStringAsFixed(0)}%',
                        style: text.labelMedium,
                      ),

                      const SizedBox(height: AppSpacing.md),
                    ],

                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Save draft',
                            variant: AppButtonVariant.secondary,
                            onPressed: isBusy ? null : _saveDraft,
                          ),
                        ),

                        const SizedBox(width: AppSpacing.md),

                        Expanded(
                          child: AppButton(
                            label: 'Publish video',
                            isLoading: state.isUploading,
                            onPressed: isBusy ? null : _publish,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

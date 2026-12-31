import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../shared/theme/app_radius.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../bloc/upload_state.dart';

class UploadVideoFilePicker extends StatelessWidget {
  const UploadVideoFilePicker({
    super.key,
    required this.format,
    required this.onPick,
    this.file,
  });

  final VideoFormat format;
  final PlatformFile? file;
  final VoidCallback onPick;

  String _fileSize(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }

    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outlineVariant),
      ),

      child: Column(
        children: [
          InkWell(
            onTap: onPick,
            borderRadius: BorderRadius.circular(AppRadius.regular),

            child: AspectRatio(
              aspectRatio: format == VideoFormat.long ? 16 / 9 : 9 / 16,

              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.regular),
                  border: Border.all(color: colors.outline),
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Icon(
                        Icons.upload_file_outlined,
                        color: colors.primary,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    Text(
                      file == null ? 'Select video file' : 'Change video file',
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    Text(
                      format == VideoFormat.long
                          ? 'MP4, MOV or MKV · Landscape 16:9'
                          : 'MP4, MOV or MKV · Vertical 9:16',
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (file != null) ...[
            const SizedBox(height: AppSpacing.md),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.regular),
                border: Border.all(color: colors.outlineVariant),
              ),

              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: colors.primary,
                    size: 20,
                  ),

                  const SizedBox(width: AppSpacing.sm),

                  Expanded(
                    child: Text(
                      file!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ),

                  const SizedBox(width: AppSpacing.sm),

                  FutureBuilder<int?>(
                    future: file!.length(),
                    builder: (context, snapshot) {
                      final bytes = snapshot.data;

                      return Text(
                        bytes == null ? '—' : _fileSize(bytes),
                        style: text.labelSmall,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

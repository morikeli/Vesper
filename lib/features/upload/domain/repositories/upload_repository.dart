import 'dart:io';

import 'package:dio/dio.dart';

import '../../data/models/video_upload_request.dart';
import '../../data/models/video_upload_response.dart';

abstract class UploadRepository {
  Future<VideoUploadResponse> uploadVideo({
    required File file,
    required VideoUploadRequest request,
    required void Function(int, int) onProgress,
    CancelToken? cancelToken,
  });

  Future<void> saveDraft(Map<String, dynamic> draft);

  Future<Map<String, dynamic>?> loadDraft();

  Future<void> clearDraft();
}

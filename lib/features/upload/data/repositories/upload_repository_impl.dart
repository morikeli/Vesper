import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/upload_repository.dart';
import '../datasources/upload_remote_datasource.dart';
import '../models/video_upload_request.dart';
import '../models/video_upload_response.dart';

class UploadRepositoryImpl implements UploadRepository {
  UploadRepositoryImpl({
    required UploadRemoteDataSource remoteDataSource,
    required this.draftKey,
  }) : _remoteDataSource = remoteDataSource;

  final UploadRemoteDataSource _remoteDataSource;
  final String draftKey;

  @override
  Future<VideoUploadResponse> uploadVideo({
    required File file,
    required VideoUploadRequest request,
    required void Function(int, int) onProgress,
    CancelToken? cancelToken,
  }) async {
    final response = await _remoteDataSource.createUpload(request);

    await _remoteDataSource.uploadVideo(
      file: file,
      uploadUrl: response.uploadUrl,
      contentType: request.contentType,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setString(draftKey, jsonEncode(draft));

    if (!saved) {
      throw StateError('Could not save draft.');
    }
  }

  @override
  Future<Map<String, dynamic>?> loadDraft() async {
    final preferences = await SharedPreferences.getInstance();

    final value = preferences.getString(draftKey);

    if (value == null) return null;

    return jsonDecode(value) as Map<String, dynamic>;
  }

  @override
  Future<void> clearDraft() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(draftKey);
  }
}

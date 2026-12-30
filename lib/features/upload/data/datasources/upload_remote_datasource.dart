import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/video_upload_request.dart';
import '../models/video_upload_response.dart';

class UploadRemoteDataSource {
  UploadRemoteDataSource(ApiClient apiClient) : _dio = apiClient.dio;

  final Dio _dio;

  final Dio _storageDio = Dio();

  Future<VideoUploadResponse> createUpload(VideoUploadRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/videos/upload',
      data: request.toJson(),
    );

    return VideoUploadResponse.fromJson(response.data!);
  }

  Future<void> uploadVideo({
    required File file,
    required String uploadUrl,
    required String contentType,
    required void Function(int, int) onProgress,
    CancelToken? cancelToken,
  }) async {
    final length = await file.length();

    await _storageDio.put<void>(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        contentType: contentType,
        headers: {Headers.contentLengthHeader: length},
        sendTimeout: const Duration(hours: 2),
        receiveTimeout: const Duration(minutes: 2),
      ),
      cancelToken: cancelToken,
      onSendProgress: onProgress,
    );
  }
}

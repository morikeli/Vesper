import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../models/video_pagination_model.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(ApiClient apiClient) : _dio = apiClient.dio;

  final Dio _dio;

  Future<VideoPaginationModel> getVideos({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/videos',
      queryParameters: {'page': page, 'page_size': pageSize},
    );

    return VideoPaginationModel.fromJson(response.data!);
  }
}

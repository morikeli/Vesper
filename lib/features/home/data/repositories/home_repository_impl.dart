import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';
import '../models/video_pagination_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({required HomeRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final HomeRemoteDataSource _remoteDataSource;

  @override
  Future<VideoPaginationModel> getVideos({int page = 1, int pageSize = 20}) {
    return _remoteDataSource.getVideos(page: page, pageSize: pageSize);
  }
}

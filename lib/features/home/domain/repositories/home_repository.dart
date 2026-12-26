import '../../data/models/video_pagination_model.dart';

abstract class HomeRepository {
  Future<VideoPaginationModel> getVideos({int page = 1, int pageSize = 20});
}

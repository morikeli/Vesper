
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';

class ApiClient {
  ApiClient._(this.dio);

  final Dio dio;

  static Future<ApiClient> create() async {
    final baseUrl = dotenv.env["API_BASE_URL"];

    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception("API_BASE_URL is not configured!");
    }

    final directory = await getApplicationDocumentsDirectory();

    final cookieJar = PersistCookieJar(
      storage: FileStorage('${directory.path}/.cookies/'),
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(CookieManager(cookieJar));

    return ApiClient._(dio);
  }
}

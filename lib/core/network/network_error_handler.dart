import 'package:dio/dio.dart';

class NetworkErrorHandler {
  NetworkErrorHandler._();

  static String getMessage(Object error) {
    if (error is! DioException) {
      return "Something went wrong. Please try again.";
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return "The connection is taking too long! Please check your internet connection and try again.";

      case DioExceptionType.sendTimeout:
        return "The request is taking too long to send! Please try again.";

      case DioExceptionType.receiveTimeout:
        return "The server is taking too long to respond! Please try again shortly.";

      case DioExceptionType.connectionError:
        return "Unable to connect to the server! Check your internet connection and try again.";

      case DioExceptionType.badResponse:
        return _getServerMessage(error);

      case DioExceptionType.badCertificate:
        return "A secure connection could not be established. Please try again later.";

      case DioExceptionType.cancel:
        return "The request was cancelled.";

      case DioExceptionType.transformTimeout:
        return "The server response took too long to process. Please try again.";

      case DioExceptionType.unknown:
        return "Something went wrong while connecting to the server. Please try again later.";
    }
  }

  static String _getServerMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final detail = data["detail"];

      if (detail is String && detail.isNotEmpty) {
        return detail;
      }

      final message = data["message"];

      if (message is String && message.isNotEmpty) {
        return message;
      }

      // Handle API validation errors.
      if (detail is List && detail.isNotEmpty) {
        return detail
            .map((item) {
              if (item is Map<String, dynamic>) {
                return item["msg"]?.toString() ?? "";
              }

              return item.toString();
            })
            .where((message) => message.isNotEmpty)
            .join("\n");
      }
    }

    return "The request failed! Please try again.";
  }
}

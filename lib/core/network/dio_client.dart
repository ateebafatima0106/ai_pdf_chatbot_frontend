import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

abstract final class DioClient {
  static Dio create() => Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 120),
      headers: {'Accept': 'application/json'},
    ),
  );
}

import 'package:flutter/foundation.dart';

abstract final class ApiConstants {
  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    final localUrl = defaultTargetPlatform == TargetPlatform.android && !kIsWeb
        ? 'http://10.0.2.2:8000/api/v1'
        : 'http://127.0.0.1:8000/api/v1';
    final url = _configuredUrl.isEmpty ? localUrl : _configuredUrl.trim();
    return url.endsWith('/') ? url : '$url/';
  }

  static const health = 'health';
  static const sessions = 'sessions';
  static const upload = 'documents/upload';
  static const ask = 'chat/ask';
}

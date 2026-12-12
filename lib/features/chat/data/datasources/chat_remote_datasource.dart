import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../models/chat_message_model.dart';
import '../models/chat_response_model.dart';
import '../models/pdf_upload_model.dart';
import '../models/session_model.dart';

class ChatRemoteDataSource {
  const ChatRemoteDataSource(this._dio);

  final Dio _dio;

  Future<void> checkHealth() => _request(() async {
    final response = await _dio.get<Object?>(ApiConstants.health);
    final body = response.data;
    if (body is! Map || body['status'] is! String) {
      throw const FormatException('Invalid health response');
    }
  });

  Future<SessionModel> createSession() => _request(() async {
    final response = await _dio.post<Object?>(ApiConstants.sessions);
    return SessionModel.fromJson(_data(response.data));
  });

  Future<ChatResponseModel> ask(ChatMessageModel message) => _request(() async {
    final response = await _dio.post<Object?>(
      ApiConstants.ask,
      data: message.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
    return ChatResponseModel.fromJson(_data(response.data));
  });

  Future<PdfUploadModel> upload({
    required String sessionId,
    required Uint8List bytes,
    required String filename,
    required ProgressCallback onProgress,
  }) => _request(() async {
    final file = MultipartFile.fromBytes(
      bytes,
      filename: filename,
      contentType: DioMediaType('application', 'pdf'),
    );
    final response = await _dio.post<Object?>(
      ApiConstants.upload,
      queryParameters: {'session_id': sessionId},
      data: FormData.fromMap({'file': file}),
      onSendProgress: onProgress,
    );
    return PdfUploadModel.fromJson(_data(response.data));
  });

  Map<String, dynamic> _data(Object? body) {
    if (body is Map<String, dynamic>) {
      if (body['success'] == false) {
        throw ApiException.fromBody(body);
      }
      final data = body['data'];
      if (body['success'] == true && data is Map<String, dynamic>) {
        return data;
      }
    }
    throw const FormatException('Invalid response envelope');
  }

  Future<T> _request<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on FormatException {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }
}

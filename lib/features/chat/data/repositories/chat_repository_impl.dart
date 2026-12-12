import 'dart:typed_data';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/chat_failure.dart';
import '../../domain/entities/chat_response.dart';
import '../../domain/entities/pdf_document.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Future<void> checkHealth() => _translate(_remote.checkHealth);

  @override
  Future<String> createSession() =>
      _translate(() async => (await _remote.createSession()).id);

  @override
  Future<ChatResponse> ask({
    required String sessionId,
    required String question,
  }) => _translate(() async {
    final response = await _remote.ask(
      ChatMessageModel(sessionId: sessionId, question: question),
    );
    return response.toEntity();
  });

  @override
  Future<UploadedPdf> upload({
    required String sessionId,
    required String filename,
    required Uint8List bytes,
    required UploadProgress onProgress,
  }) => _translate(() async {
    final response = await _remote.upload(
      sessionId: sessionId,
      bytes: bytes,
      filename: filename,
      onProgress: (sent, total) =>
          onProgress(total > 0 ? (sent / total).clamp(0.0, 1.0) : null),
    );
    return response.toEntity();
  });

  Future<T> _translate<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on ApiException catch (error) {
      throw ChatFailure(
        error.message,
        sessionExpired: error.code == 'SESSION_NOT_FOUND',
      );
    }
  }
}

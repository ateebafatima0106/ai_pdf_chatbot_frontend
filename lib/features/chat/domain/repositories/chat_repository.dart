import 'dart:typed_data';

import '../entities/chat_response.dart';
import '../entities/pdf_document.dart';

typedef UploadProgress = void Function(double? fraction);

abstract interface class ChatRepository {
  Future<void> checkHealth();
  Future<String> createSession();

  Future<ChatResponse> ask({
    required String sessionId,
    required String question,
  });

  Future<UploadedPdf> upload({
    required String sessionId,
    required String filename,
    required Uint8List bytes,
    required UploadProgress onProgress,
  });
}

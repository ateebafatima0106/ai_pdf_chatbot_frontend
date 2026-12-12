import 'dart:typed_data';

import '../entities/chat_failure.dart';
import '../entities/pdf_document.dart';
import '../repositories/chat_repository.dart';

class UploadPdf {
  const UploadPdf(this._repository);

  static const maxBytes = 10 * 1024 * 1024;
  final ChatRepository _repository;

  void validate(SelectedPdf file) {
    if (!file.filename.toLowerCase().endsWith('.pdf')) {
      throw const ChatFailure('Choose a PDF file.');
    }
    _validateSize(file.size);
  }

  void _validateSize(int size) {
    if (size <= 0) {
      throw const ChatFailure('This PDF is empty. Choose another file.');
    }
    if (size > maxBytes) {
      throw const ChatFailure('Choose a PDF that is 10 MB or smaller.');
    }
  }

  Future<UploadedPdf> call(
    String sessionId,
    SelectedPdf file,
    UploadProgress onProgress,
  ) async {
    validate(file);
    final Uint8List bytes;
    try {
      bytes = await file.readBytes();
    } catch (_) {
      throw const ChatFailure(
        'We couldn’t read this PDF. Select it again or choose another one.',
      );
    }
    _validateSize(bytes.length);
    return _repository.upload(
      sessionId: sessionId,
      filename: file.filename,
      bytes: bytes,
      onProgress: onProgress,
    );
  }
}

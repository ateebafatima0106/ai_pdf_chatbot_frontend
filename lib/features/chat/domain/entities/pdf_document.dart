import 'dart:typed_data';

class SelectedPdf {
  const SelectedPdf({
    required this.filename,
    required this.readBytes,
    required this.size,
  });

  final String filename;
  final Future<Uint8List> Function() readBytes;
  final int size;
}

class UploadedPdf {
  const UploadedPdf({
    required this.sessionId,
    required this.filename,
    required this.totalPages,
    required this.totalChunks,
  });

  final String sessionId;
  final String filename;
  final int totalPages;
  final int totalChunks;
}

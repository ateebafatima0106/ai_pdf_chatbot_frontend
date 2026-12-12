import '../../domain/entities/pdf_document.dart';

class PdfUploadModel {
  const PdfUploadModel(this.sessionId, this.filename, this.pages, this.chunks);

  factory PdfUploadModel.fromJson(Map<String, dynamic> json) {
    final sessionId = json['session_id'];
    final filename = json['filename'];
    final pages = json['total_pages'];
    final chunks = json['total_chunks'];
    if (sessionId is! String ||
        filename is! String ||
        pages is! int ||
        chunks is! int) {
      throw const FormatException('Invalid upload response');
    }
    return PdfUploadModel(sessionId, filename, pages, chunks);
  }

  final String sessionId;
  final String filename;
  final int pages;
  final int chunks;

  UploadedPdf toEntity() => UploadedPdf(
    sessionId: sessionId,
    filename: filename,
    totalPages: pages,
    totalChunks: chunks,
  );
}

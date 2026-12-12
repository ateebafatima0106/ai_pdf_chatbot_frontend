import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.code});

  final String message;
  final String? code;

  static const _unreachable =
      'We couldn’t connect. Check your connection and try again.';
  static const _tryAgain = 'Something went wrong. Please try again.';
  static const _busy =
      'The assistant is busy right now. Try again in a moment.';
  static const _smallerPdf = 'This PDF is too large. Choose a smaller one.';
  static const _tooMany = 'Please wait a moment before trying again.';

  factory ApiException.fromBody(Object? body, {int? statusCode}) {
    final error = body is Map ? body['error'] : null;
    final rawCode = error is Map ? error['code'] : null;
    final code = rawCode is String ? rawCode : null;
    final detail = error is Map ? error['message'] : null;

    // Match known server responses and display only app-written text.
    final message = switch (code) {
      'SESSION_NOT_FOUND' =>
        'This chat has ended. Start a new chat to continue.',
      'BACKEND_UNREACHABLE' => _unreachable,
      'AI_SERVICE_ERROR' => _busy,
      'FILE_TOO_LARGE' => _smallerPdf,
      'TOO_MANY_REQUESTS' => _tooMany,
      'INVALID_PDF' || 'BAD_REQUEST' => switch (detail) {
        'Only PDF files are allowed.' ||
        'Invalid file content type.' => 'Choose a PDF file and try again.',
        'Uploaded PDF is empty.' ||
        'PDF contains no pages.' => 'This PDF is empty. Choose another file.',
        'Password-protected PDFs are not supported.' =>
          'This PDF is locked. Choose an unlocked copy or another PDF.',
        String text when text.startsWith('No readable text found') => 'We couldn’t find text to read. If this PDF is a scan, try a PDF with selectable text.',
        'No text chunks could be generated.' =>
          'We couldn’t find text to read. Choose another PDF.',
        'Invalid or corrupted PDF file.' => 'We couldn’t open this PDF. Try another copy or choose a different file.',
        _ => _tryAgain,
      },
      _ => switch (statusCode) {
        413 => _smallerPdf,
        429 => _tooMany,
        502 || 503 => _busy,
        _ => _tryAgain,
      },
    };
    return ApiException(message, code: code);
  }

  factory ApiException.fromDio(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const ApiException(
        'This took longer than expected. Please try again.',
      ),
      DioExceptionType.badResponse => ApiException.fromBody(
        error.response?.data,
        statusCode: error.response?.statusCode,
      ),
      DioExceptionType.connectionError => const ApiException(_unreachable),
      DioExceptionType.unknown when error.error is FormatException =>
        const ApiException(_tryAgain),
      DioExceptionType.unknown => const ApiException(_unreachable),
      _ => const ApiException(_tryAgain),
    };
  }
}

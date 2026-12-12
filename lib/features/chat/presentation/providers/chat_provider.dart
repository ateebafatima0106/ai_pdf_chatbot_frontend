import 'package:flutter/foundation.dart';

import '../../../../core/utils/pdf_picker.dart';
import '../../domain/entities/chat_failure.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/pdf_document.dart';
import '../../domain/usecases/create_session.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/upload_pdf.dart';

enum ChatOperation { starting, pickingPdf, uploadingPdf, sending }

class ChatProvider extends ChangeNotifier {
  ChatProvider({
    required this._createSession,
    required this._sendMessage,
    required this._uploadPdf,
    required this._pdfPicker,
  });

  final CreateSession _createSession;
  final SendMessage _sendMessage;
  final UploadPdf _uploadPdf;
  final PdfPicker _pdfPicker;
  final List<ChatMessage> _messages = [];

  String? _sessionId;
  ChatOperation? _operation;
  SelectedPdf? _selectedPdf;
  UploadedPdf? _uploadedPdf;
  double? _uploadProgress;
  String? _error;
  bool _disposed = false;

  String? get sessionId => _sessionId;
  ChatOperation? get operation => _operation;
  bool get isBusy => _operation != null;
  bool get canUseSession => _sessionId != null && !isBusy;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  SelectedPdf? get selectedPdf => _selectedPdf;
  UploadedPdf? get uploadedPdf => _uploadedPdf;
  double? get uploadProgress => _uploadProgress;
  String? get error => _error;

  Future<bool> initialize() =>
      _sessionId != null ? Future.value(true) : startNewChat(checkHealth: true);

  Future<bool> startNewChat({bool checkHealth = false}) async {
    if (isBusy) return false;

    _begin(ChatOperation.starting);
    try {
      final newSessionId = await _createSession(checkHealth: checkHealth);
      _sessionId = newSessionId;
      _messages.clear();
      _selectedPdf = null;
      _uploadedPdf = null;
      _uploadProgress = null;
      return true;
    } on ChatFailure catch (failure) {
      _handleFailure(failure);
      return false;
    } finally {
      _finish();
    }
  }

  Future<void> selectPdf() async {
    if (!canUseSession) return;

    _begin(ChatOperation.pickingPdf);
    try {
      final file = await _pdfPicker.pick();
      if (file != null) {
        _uploadPdf.validate(file);
        _selectedPdf = file;
      }
    } on ChatFailure catch (failure) {
      _handleFailure(failure);
    } catch (_) {
      _error = 'We couldn’t open the file picker. Try choosing a PDF again.';
    } finally {
      _finish();
    }
  }

  void removeSelection() {
    if (isBusy) return;
    _selectedPdf = null;
    _error = null;
    _publish();
  }

  Future<void> uploadSelectedPdf() async {
    final sessionId = _sessionId;
    final file = _selectedPdf;
    if (!canUseSession || sessionId == null || file == null) return;

    _uploadProgress = null;
    _begin(ChatOperation.uploadingPdf);
    try {
      _uploadedPdf = await _uploadPdf(sessionId, file, (progress) {
        _uploadProgress = progress;
        _publish();
      });
      _selectedPdf = null;
    } on ChatFailure catch (failure) {
      _handleFailure(failure);
    } finally {
      _uploadProgress = null;
      _finish();
    }
  }

  Future<bool> send(String question) async {
    final sessionId = _sessionId;
    final text = question.trim();
    if (!canUseSession || sessionId == null || text.isEmpty) return false;

    _messages.add(
      ChatMessage(text: text, role: ChatRole.user, timestamp: DateTime.now()),
    );
    _begin(ChatOperation.sending);
    try {
      final response = await _sendMessage(sessionId, text);
      _messages.add(
        ChatMessage(
          text: response.answer,
          role: ChatRole.assistant,
          sourcePages: response.sourcePages,
          timestamp: DateTime.now(),
        ),
      );
      return true;
    } on ChatFailure catch (failure) {
      _messages.removeLast();
      _handleFailure(failure);
      return false;
    } finally {
      _finish();
    }
  }

  void _handleFailure(ChatFailure failure) {
    if (failure.sessionExpired) {
      _sessionId = null;
      _uploadedPdf = null;
      _error = 'This chat has ended. Start a new chat to continue.';
      return;
    }
    _error = failure.message;
  }

  void _begin(ChatOperation operation) {
    _operation = operation;
    _error = null;
    _publish();
  }

  void _finish() {
    _operation = null;
    _publish();
  }

  void _publish() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

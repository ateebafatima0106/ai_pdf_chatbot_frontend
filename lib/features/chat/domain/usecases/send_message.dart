import '../entities/chat_failure.dart';
import '../entities/chat_response.dart';
import '../repositories/chat_repository.dart';

class SendMessage {
  const SendMessage(this._repository);

  static const maxQuestionLength = 2000;
  final ChatRepository _repository;

  Future<ChatResponse> call(String sessionId, String question) async {
    final text = question.trim();
    if (text.isEmpty) {
      throw const ChatFailure('Enter a question before sending it.');
    }
    if (text.runes.length > maxQuestionLength) {
      throw const ChatFailure(
        'Shorten your question to 2,000 characters or fewer.',
      );
    }
    return _repository.ask(sessionId: sessionId, question: text);
  }
}

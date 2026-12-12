import '../../domain/entities/chat_response.dart';

class ChatResponseModel {
  const ChatResponseModel(this.answer, this.sourcePages);

  factory ChatResponseModel.fromJson(Map<String, dynamic> json) {
    final answer = json['answer'];
    final sources = json['sources'];
    if (answer is! String || answer.isEmpty || sources is! List) {
      throw const FormatException('Invalid chat response');
    }

    final pages = <int>{};
    for (final source in sources) {
      final pageNumber = source is Map ? source['page_number'] : null;
      if (pageNumber is! int || pageNumber < 1) {
        throw const FormatException('Invalid source page');
      }
      pages.add(pageNumber);
    }
    return ChatResponseModel(answer, List.unmodifiable(pages));
  }

  final String answer;
  final List<int> sourcePages;

  ChatResponse toEntity() =>
      ChatResponse(answer: answer, sourcePages: sourcePages);
}

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.role,
    this.sourcePages = const [],
    this.timestamp,
  });

  final String text;
  final ChatRole role;
  final List<int> sourcePages;
  final DateTime? timestamp;
}

class ChatMessageModel {
  const ChatMessageModel({required this.sessionId, required this.question});

  final String sessionId;
  final String question;

  Map<String, String> toJson() => {
    'session_id': sessionId,
    'question': question,
  };
}

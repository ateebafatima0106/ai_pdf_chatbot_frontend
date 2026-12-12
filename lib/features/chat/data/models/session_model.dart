class SessionModel {
  const SessionModel(this.id);

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final id = json['session_id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Missing session ID');
    }
    return SessionModel(id);
  }

  final String id;
}

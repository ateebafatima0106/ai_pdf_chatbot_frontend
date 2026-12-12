class ChatFailure implements Exception {
  const ChatFailure(this.message, {this.sessionExpired = false});

  final String message;
  final bool sessionExpired;
}

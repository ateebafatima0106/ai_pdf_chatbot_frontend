import '../repositories/chat_repository.dart';

class CreateSession {
  const CreateSession(this._repository);

  final ChatRepository _repository;

  Future<String> call({bool checkHealth = false}) async {
    if (checkHealth) {
      await _repository.checkHealth();
    }
    return _repository.createSession();
  }
}

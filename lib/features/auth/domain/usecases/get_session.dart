import '../session.dart';
import '../session_repository.dart';

class GetSession {
  const GetSession(this._repository);

  final SessionRepository _repository;

  Future<Session> call() => _repository.current();
}

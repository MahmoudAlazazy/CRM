import '../app_role.dart';
import '../session_repository.dart';

/// Demo sign-in: switches the active role until a real backend exists.
class SetRole {
  const SetRole(this._repository);

  final SessionRepository _repository;

  Future<void> call(AppRole role) => _repository.saveRole(role);
}

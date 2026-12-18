import '../agenda_repository.dart';
import '../appointment.dart';

/// Saves the result of a meeting: attended, no-show or postponed.
class RecordAppointmentResult {
  const RecordAppointmentResult(this._repository);

  final AgendaRepository _repository;

  Future<void> call(
    String id, {
    AppointmentOutcome? outcome,
    CustomerInterest? interest,
  }) =>
      _repository.recordResult(id, outcome: outcome, interest: interest);
}

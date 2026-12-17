import '../agenda_repository.dart';
import '../appointment.dart';

/// Reads the weekly agenda.
class GetAgenda {
  const GetAgenda(this._repository);

  final AgendaRepository _repository;

  Future<List<Appointment>> call() => _repository.fetchAppointments();
}

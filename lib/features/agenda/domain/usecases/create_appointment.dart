import '../agenda_repository.dart';
import '../appointment.dart';

/// Books a new appointment and asks the backend to send the confirmation.
class CreateAppointment {
  const CreateAppointment(this._repository);

  final AgendaRepository _repository;

  Future<Appointment?> call(AppointmentDraft draft) =>
      _repository.createAppointment(draft);
}

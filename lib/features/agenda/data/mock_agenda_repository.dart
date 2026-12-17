import '../domain/agenda_repository.dart';
import '../domain/appointment.dart';
import 'mock_agenda_data.dart';

/// In-memory demo agenda. No network calls in phase 1.
class MockAgendaRepository implements AgendaRepository {
  const MockAgendaRepository();

  @override
  Future<List<Appointment>> fetchAppointments() async =>
      MockAgendaData.appointments;

  @override
  Future<void> createAppointment(AppointmentDraft draft) async {}
}

import 'appointment.dart';

/// Source of the agenda.
abstract interface class AgendaRepository {
  Future<List<Appointment>> fetchAppointments();

  Future<void> createAppointment(AppointmentDraft draft);
}

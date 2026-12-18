import 'appointment.dart';

/// Source of the agenda.
abstract interface class AgendaRepository {
  Future<List<Appointment>> fetchAppointments();

  /// Books the appointment and returns it as the server stored it.
  Future<Appointment?> createAppointment(AppointmentDraft draft);

  /// Saves what came out of the meeting.
  Future<void> recordResult(
    String id, {
    AppointmentOutcome? outcome,
    CustomerInterest? interest,
  });
}

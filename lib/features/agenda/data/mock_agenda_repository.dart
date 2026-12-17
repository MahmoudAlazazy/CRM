import '../domain/agenda_repository.dart';
import '../domain/appointment.dart';
import 'mock_agenda_data.dart';

/// In-memory demo agenda. No network calls in phase 1.
class MockAgendaRepository implements AgendaRepository {
  const MockAgendaRepository();

  /// Demo state: what the user books in this run shows up straight away.
  static final List<Appointment> _booked = <Appointment>[];

  @override
  Future<List<Appointment>> fetchAppointments() async => <Appointment>[
    ...MockAgendaData.appointments,
    ..._booked,
  ];

  @override
  Future<void> createAppointment(AppointmentDraft draft) async {
    _booked.add(
      Appointment(
        id: 'apt-${_booked.length + 1}-${draft.leadName.hashCode}',
        title: draft.title,
        leadName: draft.leadName,
        type: draft.type,
        dayLabel: 'الخميس 17',
        timeLabel: draft.timeLabel,
        durationMinutes: draft.durationMinutes,
        place: draft.place,
        ownerName: draft.ownerName,
        confirmationSent: draft.sendConfirmation,
      ),
    );
  }
}

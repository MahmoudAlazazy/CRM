import '../domain/agenda_repository.dart';
import '../domain/appointment.dart';
import 'mock_agenda_data.dart';

/// In-memory demo agenda, used by the tests only.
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
  Future<Appointment?> createAppointment(AppointmentDraft draft) async {
    final Appointment created = Appointment(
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
    );
    _booked.add(created);
    return created;
  }

  @override
  Future<void> recordResult(
    String id, {
    AppointmentOutcome? outcome,
    CustomerInterest? interest,
  }) async {
    final int index = _booked.indexWhere((Appointment item) => item.id == id);
    if (index != -1) {
      _booked[index] =
          _booked[index].copyWith(outcome: outcome, interest: interest);
    }
  }
}

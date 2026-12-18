import '../../../core/api/api_client.dart';
import '../domain/agenda_repository.dart';
import '../domain/agenda_labels.dart';
import '../domain/appointment.dart';

/// The agenda, read from the server.
class ApiAgendaRepository implements AgendaRepository {
  ApiAgendaRepository(this._client);

  final ApiClient _client;

  static AppointmentType _type(String? raw) => switch (raw) {
    'onlineMeeting' => AppointmentType.onlineMeeting,
    'call' => AppointmentType.call,
    'office' => AppointmentType.office,
    _ => AppointmentType.viewing,
  };

  static String _typeValue(AppointmentType type) => switch (type) {
    AppointmentType.viewing => 'viewing',
    AppointmentType.onlineMeeting => 'onlineMeeting',
    AppointmentType.call => 'call',
    AppointmentType.office => 'office',
  };

  Appointment _appointment(Map<String, dynamic> row) {
    final DateTime startsAt =
        DateTime.tryParse('${row['startsAt'] ?? ''}')?.toLocal() ??
            DateTime.now();
    return Appointment(
      id: '${row['id']}',
      title: (row['title'] as String?) ?? '',
      leadName: (row['leadName'] as String?) ?? '',
      type: _type(row['type'] as String?),
      dayLabel: agendaDayLabel(startsAt),
      timeLabel: agendaTimeLabel(startsAt),
      durationMinutes: (row['durationMinutes'] as num?)?.toInt() ?? 30,
      place: (row['place'] as String?) ?? '',
      ownerName: (row['ownerName'] as String?) ?? '',
      confirmationSent: (row['confirmationSent'] as bool?) ?? false,
      outcome: switch (row['outcome']) {
        'attended' => AppointmentOutcome.attended,
        'noShow' => AppointmentOutcome.noShow,
        'postponed' => AppointmentOutcome.postponed,
        _ => null,
      },
      interest: switch (row['interest']) {
        'interested' => CustomerInterest.interested,
        'notInterested' => CustomerInterest.notInterested,
        _ => null,
      },
    );
  }

  @override
  Future<List<Appointment>> fetchAppointments() async {
    final ApiResponse response = await _client.get('/appointments');
    final List<dynamic> data =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return data
        .map((dynamic row) => _appointment(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Appointment?> createAppointment(AppointmentDraft draft) async {
    final ({int hour, int minute})? time = parseAgendaTime(draft.timeLabel);
    final DateTime day = draft.date ?? DateTime.now();
    final DateTime startsAt = DateTime(
      day.year,
      day.month,
      day.day,
      time?.hour ?? 10,
      time?.minute ?? 0,
    );
    final ApiResponse response =
        await _client.post('/appointments', body: <String, Object?>{
      'title': draft.title,
      'leadName': draft.leadName,
      'ownerName': draft.ownerName,
      'type': _typeValue(draft.type),
      'startsAt': startsAt.toUtc().toIso8601String(),
      'durationMinutes': draft.durationMinutes,
      'place': draft.place,
      'remindCustomer': draft.remindCustomer,
      'remindEmployee': draft.remindEmployee,
    });
    final Object? data = response.asObject['data'];
    if (data is Map<String, dynamic>) {
      return _appointment(data);
    }
    return null;
  }

  @override
  Future<void> recordResult(
    String id, {
    AppointmentOutcome? outcome,
    CustomerInterest? interest,
  }) async {
    await _client.patch('/appointments/$id', body: <String, Object?>{
      if (outcome != null)
        'outcome': switch (outcome) {
          AppointmentOutcome.attended => 'attended',
          AppointmentOutcome.noShow => 'noShow',
          AppointmentOutcome.postponed => 'postponed',
        },
      if (interest != null)
        'interest': switch (interest) {
          CustomerInterest.interested => 'interested',
          CustomerInterest.notInterested => 'notInterested',
        },
    });
  }
}

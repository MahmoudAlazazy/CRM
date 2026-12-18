import '../domain/agenda_labels.dart';
import '../domain/appointment.dart';

/// Demo agenda for the current week, used by the tests only.
abstract final class MockAgendaData {
  static DateTime _day(int weekday, int hour, int minute) {
    final DateTime sunday = agendaWeekStart(DateTime.now());
    // Sunday is 7 in DateTime.weekday; the strip starts on Sunday.
    final DateTime day = sunday.add(Duration(days: weekday % 7));
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static List<Appointment> get appointments {
    final DateTime viewing = _day(DateTime.thursday, 12, 30);
    final DateTime call = _day(DateTime.thursday, 15, 0);
    final DateTime online = _day(DateTime.friday, 11, 0);
    return <Appointment>[
      Appointment(
        id: 'apt-mariam',
        title: 'معاينة وحدة',
        leadName: 'مريم عادل',
        type: AppointmentType.viewing,
        dayLabel: agendaDayLabel(viewing),
        timeLabel: agendaTimeLabel(viewing),
        durationMinutes: 45,
        place: 'التجمع الخامس · مشروع سكنا 1',
        ownerName: 'عمر حسن',
        confirmationSent: true,
      ),
      Appointment(
        id: 'apt-ahmed',
        title: 'مكالمة تعريفية',
        leadName: 'أحمد سامي',
        type: AppointmentType.call,
        dayLabel: agendaDayLabel(call),
        timeLabel: agendaTimeLabel(call),
        durationMinutes: 20,
        place: 'مكالمة',
        ownerName: 'سلمى ناصر',
        confirmationSent: false,
      ),
      Appointment(
        id: 'apt-nada',
        title: 'ميتينج أونلاين',
        leadName: 'ندي محمود',
        type: AppointmentType.onlineMeeting,
        dayLabel: agendaDayLabel(online),
        timeLabel: agendaTimeLabel(online),
        durationMinutes: 30,
        place: 'Google Meet',
        ownerName: 'عمر حسن',
        confirmationSent: true,
      ),
    ];
  }
}

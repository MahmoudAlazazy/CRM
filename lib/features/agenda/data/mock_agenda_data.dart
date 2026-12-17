import '../domain/appointment.dart';

/// Demo agenda for the current week.
abstract final class MockAgendaData {
  static const List<Appointment> appointments = <Appointment>[
    Appointment(
      id: 'apt-mariam',
      title: 'معاينة وحدة',
      leadName: 'مريم عادل',
      type: AppointmentType.viewing,
      dayLabel: 'الخميس 17',
      timeLabel: '12:30 م',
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
      dayLabel: 'الخميس 17',
      timeLabel: '3:00 م',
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
      dayLabel: 'الجمعة 18',
      timeLabel: '11:00 ص',
      durationMinutes: 30,
      place: 'Google Meet',
      ownerName: 'عمر حسن',
      confirmationSent: true,
    ),
  ];
}

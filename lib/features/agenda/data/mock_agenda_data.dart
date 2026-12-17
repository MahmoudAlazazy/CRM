import '../domain/appointment.dart';

/// Demo agenda for the current week.
abstract final class MockAgendaData {
  static const List<Appointment> appointments = <Appointment>[
    Appointment(
      id: 'apt-mariam',
      title: 'معاينة وحدة',
      leadName: 'مريم عادل',
      type: AppointmentType.viewing,
      dayLabel: 'الخميس ١٧',
      timeLabel: '١٢:٣٠ م',
      durationMinutes: 45,
      place: 'التجمع الخامس · مشروع سكنا ١',
      ownerName: 'عمر حسن',
      confirmationSent: true,
    ),
    Appointment(
      id: 'apt-ahmed',
      title: 'مكالمة تعريفية',
      leadName: 'أحمد سامي',
      type: AppointmentType.call,
      dayLabel: 'الخميس ١٧',
      timeLabel: '٣:٠٠ م',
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
      dayLabel: 'الجمعة ١٨',
      timeLabel: '١١:٠٠ ص',
      durationMinutes: 30,
      place: 'Google Meet',
      ownerName: 'عمر حسن',
      confirmationSent: true,
    ),
  ];
}

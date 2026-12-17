import '../domain/employee_profile.dart';

/// Demo employee: the same sales agent the leads, agenda and chats belong to.
abstract final class MockStaffData {
  static const EmployeeProfile omar = EmployeeProfile(
    name: 'عمر حسن',
    role: 'سيلز',
    team: 'فريق المبيعات الأول',
    lastLogin: 'النهارده 8:45 ص',
    presence: EmployeePresence.available,
    customers: 42,
    replySeconds: 135,
    monthViewings: 9,
    deals: 4,
    availableMinutes: 260,
    busyMinutes: 95,
    breakMinutes: 35,
    attendance: <AttendanceEntry>[
      AttendanceEntry(day: 'النهارده', checkIn: '8:45 ص'),
      AttendanceEntry(day: 'امبارح', checkIn: '8:52 ص', checkOut: '6:10 م'),
      AttendanceEntry(day: 'الأحد', checkIn: '9:05 ص', checkOut: '5:48 م'),
    ],
    actions: <EmployeeAction>[
      EmployeeAction(
        title: 'رد على محادثة',
        detail: 'مريم · شقة التجمع الخامس',
        time: 'قبل 12 دقيقة',
      ),
      EmployeeAction(
        title: 'أضاف معاينة',
        detail: 'أحمد سامي · برج النيل · بكره 5:00 م',
        time: 'قبل ساعة',
      ),
      EmployeeAction(
        title: 'نقل ليد للمرحلة',
        detail: 'سلمى عادل ← تفاوض',
        time: 'قبل 3 ساعات',
      ),
      EmployeeAction(
        title: 'سجّل انصراف',
        detail: 'من الموبايل',
        time: 'امبارح 6:10 م',
      ),
    ],
  );
}

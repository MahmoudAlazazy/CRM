import '../domain/employee_profile.dart';

/// Demo employee: the same sales agent the leads, agenda and chats belong to.
abstract final class MockStaffData {
  static const EmployeeProfile omar = EmployeeProfile(
    name: 'عمر حسن',
    role: 'سيلز',
    team: 'فريق المبيعات الأول',
    lastLogin: 'النهارده ٨:٤٥ ص',
    presence: EmployeePresence.available,
    customers: 42,
    replySeconds: 135,
    monthViewings: 9,
    deals: 4,
    availableMinutes: 260,
    busyMinutes: 95,
    breakMinutes: 35,
    attendance: <AttendanceEntry>[
      AttendanceEntry(day: 'النهارده', checkIn: '٨:٤٥ ص'),
      AttendanceEntry(day: 'امبارح', checkIn: '٨:٥٢ ص', checkOut: '٦:١٠ م'),
      AttendanceEntry(day: 'الأحد', checkIn: '٩:٠٥ ص', checkOut: '٥:٤٨ م'),
    ],
    actions: <EmployeeAction>[
      EmployeeAction(
        title: 'رد على محادثة',
        detail: 'مريم · شقة التجمع الخامس',
        time: 'قبل ١٢ دقيقة',
      ),
      EmployeeAction(
        title: 'أضاف معاينة',
        detail: 'أحمد سامي · برج النيل · بكره ٥:٠٠ م',
        time: 'قبل ساعة',
      ),
      EmployeeAction(
        title: 'نقل ليد للمرحلة',
        detail: 'سلمى عادل ← تفاوض',
        time: 'قبل ٣ ساعات',
      ),
      EmployeeAction(
        title: 'سجّل انصراف',
        detail: 'من الموبايل',
        time: 'امبارح ٦:١٠ م',
      ),
    ],
  );
}

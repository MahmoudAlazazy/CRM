/// One employee's profile, as the manager sees it (guide: بروفايل الموظف).
enum EmployeePresence { available, busy, onBreak, offline }

/// One attendance day: check-in and check-out taken from the phone.
class AttendanceEntry {
  const AttendanceEntry({
    required this.day,
    required this.checkIn,
    this.checkOut,
  });

  final String day;
  final String checkIn;

  /// Null while the employee is still checked in.
  final String? checkOut;
}

/// One line in "آخر حاجة عملها في السيستم".
class EmployeeAction {
  const EmployeeAction({
    required this.title,
    required this.detail,
    required this.time,
  });

  final String title;
  final String detail;
  final String time;
}

class EmployeeProfile {
  const EmployeeProfile({
    required this.name,
    required this.role,
    required this.team,
    required this.lastLogin,
    required this.presence,
    required this.customers,
    required this.replySeconds,
    required this.monthViewings,
    required this.deals,
    required this.availableMinutes,
    required this.busyMinutes,
    required this.breakMinutes,
    required this.attendance,
    required this.actions,
  });

  final String name;
  final String role;
  final String team;

  /// آخر مرة دخل.
  final String lastLogin;
  final EmployeePresence presence;

  /// عدد عملائه.
  final int customers;

  /// سرعة رده بالثواني.
  final int replySeconds;

  /// معاينات الشهر.
  final int monthViewings;

  /// تعاقداته.
  final int deals;

  final int availableMinutes;
  final int busyMinutes;
  final int breakMinutes;

  final List<AttendanceEntry> attendance;
  final List<EmployeeAction> actions;

  int get workedMinutes => availableMinutes + busyMinutes + breakMinutes;
}

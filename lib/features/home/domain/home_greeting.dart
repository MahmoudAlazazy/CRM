/// The greeting and the date line on the home header, both taken from the clock
/// in the device's own timezone and from the signed-in user's name.

/// Dawn: before this hour it is still night, so the greeting stays evening.
const int kDawnHour = 5;

/// Noon: from here until dawn the greeting is evening.
const int kNoonHour = 12;

const List<String> _weekdays = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// «صباح الخير يا محمود» between 05:00 and 11:59, «مساء الخير يا محمود» from
/// 12:00 until 04:59 — including the small hours, which are not morning.
/// With no name it is the plain greeting, never «يا ».
String greetingFor(DateTime now, String? fullName) {
  final bool morning = now.hour >= kDawnHour && now.hour < kNoonHour;
  final String base = morning ? 'صباح الخير' : 'مساء الخير';
  final String first = (fullName ?? '').trim().split(RegExp(r'\s+')).first;
  return first.isEmpty ? base : '$base يا $first';
}

/// «السبت، 19 ديسمبر» — the real day, not a fixed line.
String dateLabelFor(DateTime now) {
  final String weekday = _weekdays[(now.weekday - 1).clamp(0, 6)];
  return '$weekday، ${now.day} ${_months[now.month - 1]}';
}

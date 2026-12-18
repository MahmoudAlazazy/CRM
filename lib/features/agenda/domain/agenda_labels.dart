/// How the agenda turns a real date into the labels the design shows, and back.

/// Short day names, Monday first, as the week strip writes them under the numbers.
const List<String> agendaShortNames = <String>[
  'إثنين',
  'ثلاثاء',
  'أربعاء',
  'خميس',
  'جمعة',
  'سبت',
  'أحد',
];

/// The full day names, Monday first, as a day is written in a label.
const List<String> agendaLongNames = <String>[
  'الإثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// "الخميس 17" — the label a day carries in the week strip.
String agendaDayLabel(DateTime date) {
  final DateTime local = date.toLocal();
  return '${agendaLongNames[local.weekday - 1]} ${local.day}';
}

/// "12:30 م" — the label an appointment's time carries on its tile.
String agendaTimeLabel(DateTime date) {
  final DateTime local = date.toLocal();
  final int hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final String minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${local.hour < 12 ? 'ص' : 'م'}';
}

/// Reads "3:00 م" back into an hour and minute.
({int hour, int minute})? parseAgendaTime(String label) {
  final RegExpMatch? match =
      RegExp(r'^(\d{1,2}):(\d{2})\s*(ص|م)$').firstMatch(label.trim());
  if (match == null) {
    return null;
  }
  int hour = int.parse(match.group(1)!);
  final int minute = int.parse(match.group(2)!);
  final bool pm = match.group(3) == 'م';
  if (pm && hour < 12) {
    hour += 12;
  }
  if (!pm && hour == 12) {
    hour = 0;
  }
  return (hour: hour, minute: minute);
}

/// The Sunday that starts [day]'s week, at midnight.
DateTime agendaWeekStart(DateTime day) {
  final DateTime local = DateTime(day.year, day.month, day.day);
  return local.subtract(Duration(days: local.weekday % 7));
}

/// The date a week-strip label points at, looking a few weeks either way so the
/// arrows' weeks resolve too. Null when the label is not one of ours.
DateTime? agendaDateForLabel(String label, {DateTime? now}) {
  final RegExpMatch? match = RegExp(r'^(\S+)\s+(\d{1,2})$').firstMatch(label.trim());
  if (match == null) {
    return null;
  }
  final String name = match.group(1)!.replaceFirst(RegExp(r'^ال'), '');
  final int number = int.parse(match.group(2)!);
  if (!agendaShortNames.contains(name)) {
    return null;
  }
  final DateTime today = now ?? DateTime.now();
  for (int offset = -28; offset <= 42; offset++) {
    final DateTime candidate = DateTime(today.year, today.month, today.day)
        .add(Duration(days: offset));
    if (candidate.day == number && agendaShortNames[candidate.weekday - 1] == name) {
      return candidate;
    }
  }
  return null;
}

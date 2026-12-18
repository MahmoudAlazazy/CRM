/// What kind of meeting is booked.
enum AppointmentType { viewing, onlineMeeting, call, office }

/// How the appointment ended.
enum AppointmentOutcome { attended, noShow, postponed }

/// Customer interest after the meeting.
enum CustomerInterest { interested, notInterested }

/// One row of the weekly agenda.
class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.leadName,
    required this.type,
    required this.dayLabel,
    required this.timeLabel,
    required this.durationMinutes,
    required this.place,
    required this.ownerName,
    required this.confirmationSent,
    this.outcome,
    this.interest,
  });

  final String id;
  final String title;
  final String leadName;
  final AppointmentType type;
  final String dayLabel;
  final String timeLabel;
  final int durationMinutes;
  final String place;
  final String ownerName;
  final bool confirmationSent;

  /// Null until the meeting time has passed and the result is recorded.
  final AppointmentOutcome? outcome;
  final CustomerInterest? interest;

  bool get needsResult => outcome == null;

  Appointment copyWith({
    AppointmentOutcome? outcome,
    CustomerInterest? interest,
  }) {
    return Appointment(
      id: id,
      title: title,
      leadName: leadName,
      type: type,
      dayLabel: dayLabel,
      timeLabel: timeLabel,
      durationMinutes: durationMinutes,
      place: place,
      ownerName: ownerName,
      confirmationSent: confirmationSent,
      outcome: outcome ?? this.outcome,
      interest: interest ?? this.interest,
    );
  }
}

/// A new appointment the user is filling in.
class AppointmentDraft {
  const AppointmentDraft({
    required this.title,
    required this.leadName,
    required this.ownerName,
    required this.type,
    required this.timeLabel,
    required this.durationMinutes,
    required this.place,
    required this.sendConfirmation,
    required this.remindCustomer,
    required this.remindEmployee,
    this.date,
  });

  final String title;
  final String leadName;
  final String ownerName;
  final AppointmentType type;
  final String timeLabel;
  final int durationMinutes;
  final String place;
  final bool sendConfirmation;
  final bool remindCustomer;
  final bool remindEmployee;

  /// The day the appointment is booked for; the time comes from [timeLabel].
  final DateTime? date;
}

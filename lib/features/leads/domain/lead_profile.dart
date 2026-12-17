import 'lead.dart';

/// A label/value pair from the "العميلة بتدور على إيه؟" grid.
class LeadFact {
  const LeadFact({required this.label, required this.value});

  final String label;
  final String value;
}

/// One entry of the contact log timeline.
class ContactLogEntry {
  const ContactLogEntry({required this.title, required this.meta});

  final String title;
  final String meta;
}

/// Everything the lead profile screen renders.
class LeadProfile {
  const LeadProfile({
    required this.lead,
    required this.heroSubtitle,
    required this.facts,
    required this.matchingUnitsSummary,
    required this.contactLog,
  });

  final Lead lead;

  /// e.g. "طلب من الموقع · المسؤول: عمر حسن".
  final String heroSubtitle;

  final List<LeadFact> facts;

  /// e.g. "3 نتائج حسب طلب مريم".
  final String matchingUnitsSummary;

  final List<ContactLogEntry> contactLog;
}

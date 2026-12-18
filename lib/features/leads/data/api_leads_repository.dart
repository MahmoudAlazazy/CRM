import '../../../core/api/api_client.dart';
import '../domain/lead.dart';
import '../domain/lead_profile.dart';
import '../domain/leads_repository.dart';

/// Reads leads from the CRM API. Every value on screen comes from the server:
/// names, stages, owners, budgets and the contact log.
class ApiLeadsRepository implements LeadsRepository {
  const ApiLeadsRepository(this._client);

  final ApiClient _client;

  static const int _pageSize = 100;
  static const int _maxPages = 10;

  @override
  Future<List<Lead>> fetchLeads({
    String? stage,
    String? owner,
    String? source,
    String? query,
  }) =>
      _fetch(status: 'open', stage: stage, owner: owner, source: source, query: query);

  @override
  Future<List<Lead>> fetchPipelineLeads() => _fetch();

  Future<List<Lead>> _fetch({
    String? status,
    String? stage,
    String? owner,
    String? source,
    String? query,
  }) async {
    final List<Lead> leads = <Lead>[];
    String? cursor;
    for (int page = 0; page < _maxPages; page++) {
      final ApiResponse response = await _client.get(
        '/leads',
        query: <String, Object?>{
          'limit': _pageSize,
          'status': ?status,
          'stage': ?stage,
          'owner': ?owner,
          'source': ?source,
          'q': ?query,
          'cursor': ?cursor,
        },
      );
      leads.addAll(response.asList.map(leadFromJson));
      final Map<String, dynamic>? pageInfo = response.page;
      final String? next = pageInfo?['nextCursor'] as String?;
      if (pageInfo == null || pageInfo['hasMore'] != true || next == null) break;
      cursor = next;
    }
    return leads;
  }

  @override
  Future<LeadProfile> fetchProfile(String leadId) async {
    final ApiResponse detail = await _client.get('/leads/$leadId');
    final Map<String, dynamic> json = detail.asObject;
    final Lead lead = leadFromJson(json);

    List<ContactLogEntry> contactLog = const <ContactLogEntry>[];
    try {
      final ApiResponse activities = await _client.get('/leads/$leadId/activities');
      contactLog = activities.asList.map(_activityFromJson).toList();
    } on ApiException {
      contactLog = const <ContactLogEntry>[];
    }

    final List<LeadFact> facts = <LeadFact>[
      if ((json['projectName'] as String?)?.isNotEmpty ?? false)
        LeadFact(label: 'المشروع', value: json['projectName'] as String),
      if (lead.budgetValue > 0) LeadFact(label: 'الميزانية', value: lead.budget),
      if ((json['requirement'] as String?)?.isNotEmpty ?? false)
        LeadFact(label: 'الطلب', value: json['requirement'] as String),
      if ((json['unitType'] as String?) != null)
        LeadFact(label: 'النوع', value: unitLabel(json['unitType'] as String?)),
      LeadFact(label: 'المصدر', value: sourceLabel(json['source'] as String?)),
      if ((json['phone'] as String?)?.isNotEmpty ?? false)
        LeadFact(label: 'الموبايل', value: json['phone'] as String),
    ];

    String matchingUnitsSummary = 'مفيش وحدات مطابقة لطلبه لحد دلوقتي';
    try {
      final ApiResponse matches = await _client.get('/units/match/$leadId');
      final int count = matches.asList.length;
      if (count > 0) {
        final String firstName = lead.name.trim().split(' ').first;
        matchingUnitsSummary =
            '$count ${count == 1 ? 'نتيجة' : 'نتائج'} حسب طلب $firstName';
      }
    } on ApiException {
      matchingUnitsSummary = 'مقدرناش نجيب الوحدات المطابقة دلوقتي';
    }

    return LeadProfile(
      lead: lead,
      heroSubtitle: lead.sourceAndOwner,
      facts: facts,
      matchingUnitsSummary: matchingUnitsSummary,
      contactLog: contactLog,
    );
  }
}

/// Maps one lead row from `GET /leads` onto the list model.
Lead leadFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic> stage =
      (json['stage'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  final Map<String, dynamic> budget =
      (json['budget'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  final Map<String, dynamic>? owner = json['owner'] as Map<String, dynamic>?;

  final String name = '${json['fullName'] ?? ''}';
  final double amount = double.tryParse('${budget['amount'] ?? 0}') ?? 0;
  final String currency = '${budget['currency'] ?? 'EGP'}';

  final String unit = unitLabel(json['unitType'] as String?);
  final String project = '${json['projectName'] ?? ''}';
  final String ownerName = '${owner?['fullName'] ?? ''}';
  final String source = sourceLabel(json['source'] as String?);

  final DateTime enteredAt =
      DateTime.tryParse('${json['stageEnteredAt'] ?? ''}')?.toLocal() ?? DateTime.now();

  return Lead(
    id: '${json['id']}',
    name: name,
    initial: name.isEmpty ? '؟' : String.fromCharCode(name.runes.first),
    unitSummary: <String>[unit, project].where((String part) => part.isNotEmpty).join(' · '),
    sourceAndOwner: <String>[source, ownerName].where((String part) => part.isNotEmpty).join(' · '),
    budget: formatBudget(amount, currency),
    stage: leadStageOf(stage['key'] as String?),
    pipelineStage: '${stage['name'] ?? ''}',
    budgetValue: amount / 1000000,
    daysInStage: DateTime.now().difference(enteredAt).inDays,
  );
}

/// The list's four chips. A won or lost lead keeps the chip of the stage it
/// reached; the pipeline board shows its real column name.
LeadStage leadStageOf(String? stageKey) {
  switch (stageKey) {
    case 'new':
      return LeadStage.newLead;
    case 'contacted':
      return LeadStage.contacted;
    case 'viewing':
      return LeadStage.viewing;
    case 'negotiation':
    case 'won':
      return LeadStage.negotiating;
    case 'lost':
    default:
      return LeadStage.contacted;
  }
}

String unitLabel(String? unitType) {
  switch (unitType) {
    case 'apartment':
      return 'شقة';
    case 'villa':
      return 'فيلا';
    case 'office':
      return 'مكتب';
    case 'shop':
      return 'محل';
    case 'land':
      return 'أرض';
    default:
      return '';
  }
}

String sourceLabel(String? source) {
  switch (source) {
    case 'website':
      return 'من الموقع';
    case 'whatsapp':
      return 'نص';
    case 'facebook':
      return 'فيسبوك';
    case 'instagram':
      return 'إنستجرام';
    case 'referral':
      return 'إحالة';
    case 'walk_in':
      return 'زيارة';
    case 'call':
      return 'تليفون';
    case 'import':
      return 'استيراد';
    case 'manual':
      return 'إدخال يدوي';
    default:
      return '';
  }
}

/// "4,8 مليون ج.م" — the same shape the list always used.
String formatBudget(double amount, String currency) {
  final String unit = currency == 'EGP' ? 'جنيه' : currency;
  if (amount <= 0) return 'بدون ميزانية';
  if (amount >= 1000000) {
    final double millions = amount / 1000000;
    // 1.5 reads «١٫٥», 2.0 reads «٢» — never «٢٫٠».
    final String number = millions == millions.roundToDouble()
        ? _arabicDigits(millions.toStringAsFixed(0))
        : _arabicDigits(millions.toStringAsFixed(1)).replaceAll('.', '٫');
    return '$number مليون $unit';
  }
  if (amount >= 1000) {
    return '${_arabicDigits((amount / 1000).toStringAsFixed(0))} ألف $unit';
  }
  return '${_arabicDigits(amount.toStringAsFixed(0))} $unit';
}

/// The same figure in Arabic-Indic digits, so the card never mixes scripts.
String _arabicDigits(String value) {
  const List<String> western = <String>['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const List<String> arabic = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  String out = value;
  for (int i = 0; i < western.length; i++) {
    out = out.replaceAll(western[i], arabic[i]);
  }
  return out;
}

ContactLogEntry _activityFromJson(Map<String, dynamic> json) {
  final Map<String, dynamic>? owner = json['owner'] as Map<String, dynamic>?;
  final String ownerName = '${owner?['fullName'] ?? ''}';
  final String when = _timeLabel(DateTime.tryParse('${json['occurredAt'] ?? ''}')?.toLocal());
  final String subject = '${json['subject'] ?? _activityLabel(json['type'] as String?)}';
  return ContactLogEntry(
    title: subject,
    meta: <String>[ownerName, when].where((String part) => part.isNotEmpty).join(' · '),
  );
}

String _activityLabel(String? type) {
  switch (type) {
    case 'call':
      return 'مكالمة';
    case 'whatsapp':
      return 'نص';
    case 'viewing':
      return 'معاينة';
    case 'meeting':
      return 'اجتماع';
    case 'note':
      return 'ملاحظة';
    case 'stage_change':
      return 'تغيير مرحلة';
    default:
      return 'نشاط';
  }
}

String _timeLabel(DateTime? at) {
  if (at == null) return '';
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(at.year, at.month, at.day);
  final int hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final String minute = at.minute.toString().padLeft(2, '0');
  final String period = at.hour < 12 ? 'ص' : 'م';
  final String clock = '$hour12:$minute $period';

  final int diffDays = today.difference(day).inDays;
  if (diffDays == 0) return 'اليوم، $clock';
  if (diffDays == 1) return 'الأمس، $clock';
  return '${at.day}/${at.month}/${at.year}';
}

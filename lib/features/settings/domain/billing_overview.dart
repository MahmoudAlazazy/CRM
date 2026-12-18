/// The company's subscription as the server reports it, plus the catalogue the
/// platform owner keeps in the database. No price or limit is written in the app.
class BillingOverview {
  const BillingOverview({
    required this.planName,
    required this.planCode,
    required this.status,
    required this.daysLeft,
    required this.usage,
    required this.plans,
    required this.planLimits,
  });

  final String planName;
  final String planCode;
  final String status;
  final int? daysLeft;
  final List<UsageRow> usage;
  final List<BillingPlan> plans;

  /// The current plan's limits as sentences, in the card's own words.
  final List<String> planLimits;

  /// The catalogue row behind the current subscription, when the server sends one.
  BillingPlan? get currentPlan {
    for (final BillingPlan plan in plans) {
      if (plan.code == planCode) return plan;
    }
    return null;
  }

  bool get isTrial => status == 'trial';

  static BillingOverview fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? plan = json['plan'] as Map<String, dynamic>?;
    final Map<String, dynamic>? subscription =
        json['subscription'] as Map<String, dynamic>?;
    final Map<String, dynamic>? counters =
        json['usage'] as Map<String, dynamic>?;
    final List<dynamic> rawPlans =
        (json['plans'] as List<dynamic>?) ?? <dynamic>[];

    final int? usersLimit = _limitOf(plan, 'users');
    final int? leadsLimit = _limitOf(plan, 'leads');
    final int users = (counters?['users'] as num?)?.toInt() ?? 0;
    final int leads = (counters?['leads'] as num?)?.toInt() ?? 0;

    return BillingOverview(
      planName: '${plan?['name'] ?? 'تجربة'}',
      planCode: '${plan?['code'] ?? 'trial'}',
      status: '${subscription?['status'] ?? 'trial'}',
      daysLeft: (subscription?['daysLeft'] as num?)?.toInt(),
      usage: <UsageRow>[
        UsageRow('المستخدمين', users, usersLimit),
        UsageRow('العملاء', leads, leadsLimit),
      ],
      plans: rawPlans
          .whereType<Map<String, dynamic>>()
          .map(BillingPlan.fromJson)
          .toList(),
      planLimits: _limitsOf(plan),
    );
  }

  static List<String> _limitsOf(Map<String, dynamic>? plan) {
    final List<dynamic> limits =
        (plan?['limits'] as List<dynamic>?) ?? <dynamic>[];
    return limits.whereType<Map<String, dynamic>>().map((Map<String, dynamic> item) {
      final Object? value = item['limitValue'];
      return switch ('${item['key']}') {
        'users' => value == null ? 'مستخدمين بلا حد' : '$value مستخدم',
        'leads' => value == null ? 'عملاء بلا حد' : '$value عميل',
        'messages' => value == null ? 'رسائل بلا حد' : '$value رسالة/شهر',
        _ => '${item['key']}: ${value ?? 'بلا حد'}',
      };
    }).toList();
  }

  static int? _limitOf(Map<String, dynamic>? plan, String key) {
    final List<dynamic> limits =
        (plan?['limits'] as List<dynamic>?) ?? <dynamic>[];
    for (final dynamic item in limits) {
      if (item is Map<String, dynamic> && '${item['key']}' == key) {
        return (item['limitValue'] as num?)?.toInt();
      }
    }
    return null;
  }
}

class UsageRow {
  const UsageRow(this.label, this.used, this.limit);

  final String label;
  final int used;
  final int? limit;

  double get ratio =>
      (limit == null || limit == 0) ? 0 : (used / limit!).clamp(0, 1);

  String get text => limit == null ? '$used / بلا حد' : '$used / $limit';
}

class BillingPlan {
  const BillingPlan({
    required this.code,
    required this.name,
    required this.tagline,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.currency,
  });

  final String code;
  final String name;
  final String tagline;
  final int monthlyPrice;
  final int yearlyPrice;
  final String currency;

  static BillingPlan fromJson(Map<String, dynamic> json) => BillingPlan(
        code: '${json['code']}',
        name: '${json['name']}',
        tagline: (json['tagline'] as String?) ?? '',
        monthlyPrice:
            int.tryParse('${json['priceMonthly']}'.split('.').first) ?? 0,
        yearlyPrice:
            int.tryParse('${json['priceYearly']}'.split('.').first) ?? 0,
        currency: '${json['currency'] ?? 'EGP'}',
      );
}

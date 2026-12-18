/// One row of the plan catalogue, exactly as the server sends it.
///
/// No price is written in the app: the numbers here come from the database and
/// the platform owner edits them.
class PlanOption {
  const PlanOption({
    required this.code,
    required this.name,
    required this.tagline,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.currency,
    required this.trialDays,
    required this.limits,
    required this.features,
  });

  final String code;
  final String name;
  final String tagline;
  final int monthlyPrice;
  final int yearlyPrice;
  final String currency;
  final int trialDays;
  final List<String> limits;
  final List<String> features;

  bool get isTrial => monthlyPrice == 0;
  int priceFor({required bool yearly}) => yearly ? yearlyPrice : monthlyPrice;

  static PlanOption fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawLimits = (json['limits'] as List<dynamic>? ?? <dynamic>[]);
    final List<String> limits = <String>[];
    for (final dynamic item in rawLimits) {
      if (item is! Map<String, dynamic>) continue;
      final Object? value = item['limitValue'];
      final String label = switch ('${item['key']}') {
        'users' => value == null ? 'مستخدمين بلا حد' : '$value مستخدم',
        'leads' => value == null ? 'عملاء بلا حد' : '$value عميل',
        'messages' => value == null ? 'رسائل بلا حد' : '$value رسالة/شهر',
        _ => '${item['key']}: ${value ?? 'بلا حد'}',
      };
      limits.add(label);
    }
    return PlanOption(
      code: '${json['code']}',
      name: '${json['name']}',
      tagline: (json['tagline'] as String?) ?? '',
      monthlyPrice: int.tryParse('${json['priceMonthly']}'.split('.').first) ?? 0,
      yearlyPrice: int.tryParse('${json['priceYearly']}'.split('.').first) ?? 0,
      currency: '${json['currency'] ?? 'EGP'}',
      trialDays: (json['trialDays'] as num?)?.toInt() ?? 0,
      limits: limits,
      features: ((json['features'] as List<dynamic>?) ?? <dynamic>[])
          .map((dynamic item) => '$item')
          .toList(),
    );
  }
}

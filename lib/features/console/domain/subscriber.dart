/// One company using the product.
class Subscriber {
  const Subscriber({
    required this.name,
    required this.field,
    required this.plan,
    required this.users,
    required this.numbers,
    required this.trial,
    this.id = '',
    this.planCode = '',
    this.status = '',
  });

  /// Builds a company row from the platform endpoint's JSON.
  factory Subscriber.fromJson(Map<String, dynamic> json) {
    final String status = (json['status'] as String?) ?? '';
    return Subscriber(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      field: (json['slug'] as String?) ?? '',
      plan: (json['planName'] as String?) ?? 'بدون باقة',
      users: (json['members'] as num?)?.toInt() ?? 0,
      numbers: 0,
      trial: status == 'trial',
      planCode: (json['planCode'] as String?) ?? '',
      status: status,
    );
  }

  final String name;
  final String field;
  final String plan;
  final int users;
  final int numbers;
  final bool trial;

  /// The server row this company came from; empty on demo data.
  final String id;
  final String planCode;
  final String status;

  bool get fromServer => id.isNotEmpty;
}

/// One plan the platform sells.
class Plan {
  const Plan({
    required this.name,
    required this.companies,
    required this.features,
  });

  final String name;
  final int companies;
  final List<String> features;
}

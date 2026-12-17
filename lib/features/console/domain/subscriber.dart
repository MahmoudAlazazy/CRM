/// One company using the product.
class Subscriber {
  const Subscriber({
    required this.name,
    required this.field,
    required this.plan,
    required this.users,
    required this.numbers,
    required this.trial,
  });

  final String name;
  final String field;
  final String plan;
  final int users;
  final int numbers;
  final bool trial;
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

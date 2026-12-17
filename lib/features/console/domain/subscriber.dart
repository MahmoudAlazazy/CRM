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

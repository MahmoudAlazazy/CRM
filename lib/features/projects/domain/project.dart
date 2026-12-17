/// Where a unit stands in the sales cycle.
enum UnitStatus { available, reserved, sold }

/// One unit inside a project.
class Unit {
  const Unit({
    required this.code,
    required this.projectId,
    required this.type,
    required this.area,
    required this.floor,
    required this.price,
    required this.downPayment,
    required this.installmentYears,
    required this.status,
    this.customerName,
  });

  final String code;
  final String projectId;
  final String type;
  final int area;
  final int floor;
  final int price;
  final int downPayment;
  final int installmentYears;
  final UnitStatus status;

  /// Set only when the unit is reserved.
  final String? customerName;
}

/// A project the company sells.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.developer,
    required this.location,
    required this.minPrice,
    required this.totalUnits,
    required this.availableUnits,
    required this.reservedUnits,
    required this.soldUnits,
  });

  final String id;
  final String name;
  final String developer;
  final String location;
  final int minPrice;
  final int totalUnits;
  final int availableUnits;
  final int reservedUnits;
  final int soldUnits;

  double get soldShare => totalUnits == 0 ? 0 : soldUnits / totalUnits;
}

/// A unit ranked for one customer, with the reason it fits.
class UnitMatch {
  const UnitMatch({
    required this.unit,
    required this.score,
    required this.reason,
    this.sent = false,
  });

  final Unit unit;
  final int score;
  final String reason;
  final bool sent;

  UnitMatch copyWith({bool? sent}) => UnitMatch(
    unit: unit,
    score: score,
    reason: reason,
    sent: sent ?? this.sent,
  );
}

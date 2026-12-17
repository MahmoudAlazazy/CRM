import '../domain/subscriber.dart';

/// Demo companies and the console counters.
abstract final class MockConsoleData {
  static const int companies = 38;
  static const int onTrial = 9;
  static const int users = 412;
  static const int numbers = 57;

  static const List<Subscriber> subscribers = <Subscriber>[
    Subscriber(
      name: 'سكنا للتطوير العقاري',
      field: 'عقارات',
      plan: 'النمو',
      users: 24,
      numbers: 6,
      trial: false,
    ),
    Subscriber(
      name: 'دار مصر للاستثمار',
      field: 'عقارات',
      plan: 'الأساسية',
      users: 8,
      numbers: 2,
      trial: true,
    ),
    Subscriber(
      name: 'بستان للعقارات',
      field: 'عقارات',
      plan: 'المؤسسات',
      users: 61,
      numbers: 11,
      trial: false,
    ),
    Subscriber(
      name: 'النخبة للتسويق',
      field: 'تسويق',
      plan: 'النمو',
      users: 15,
      numbers: 4,
      trial: true,
    ),
    Subscriber(
      name: 'مدينة نصر للتطوير',
      field: 'عقارات',
      plan: 'الأساسية',
      users: 6,
      numbers: 1,
      trial: false,
    ),
  ];
}

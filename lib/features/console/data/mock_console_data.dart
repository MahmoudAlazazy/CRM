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

  static const List<Plan> plans = <Plan>[
    Plan(
      name: 'الأساسية',
      companies: 14,
      features: <String>[
        'مستخدمين لـ 10',
        'رقم واتساب واحد',
        'العملاء والمحادثات',
        'الأجندة والمعاينات',
      ],
    ),
    Plan(
      name: 'النمو',
      companies: 19,
      features: <String>[
        'مستخدمين لـ 30',
        '3 أرقام واتساب',
        'الرسائل الجماعية والأوتوميشن',
        'الرد الآلي ومساعد السيلز',
      ],
    ),
    Plan(
      name: 'المؤسسات',
      companies: 5,
      features: <String>[
        'مستخدمين بلا حد',
        'أرقام واتساب بلا حد',
        'التقارير المتقدمة',
        'دعم مخصص',
      ],
    ),
  ];
}

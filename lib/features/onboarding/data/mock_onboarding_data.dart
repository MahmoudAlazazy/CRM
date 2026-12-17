/// Demo choices for the setup flow, kept in one place so no screen
/// hardcodes them.
abstract final class MockOnboardingData {
  /// Suggested real-estate stages: the same seven stages the pipeline board
  /// uses, in the same order.
  static const List<String> realEstateStages = <String>[
    'جديد',
    'تم التواصل',
    'مؤهل',
    'معاينة',
    'تفاوض',
    'حجز',
    'تعاقد',
  ];

  static const List<String> timezones = <String>[
    'القاهرة · GMT+2',
    'الرياض · GMT+3',
    'دبي · GMT+4',
    'الكويت · GMT+3',
  ];

  static const List<String> teamSizes = <String>[
    '1 – 5',
    '6 – 20',
    'أكتر من 20',
  ];

  /// Where a lead goes when nobody answers it in time.
  static const List<String> lateReplyTargets = <String>[
    'السيلز اللي بعده',
    'بنك الليدز',
    'الذكاء الاصطناعي',
  ];
}

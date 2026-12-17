import '../domain/ai_models.dart';

/// Demo content for the AI screens.
abstract final class MockAiData {
  static const List<String> triggers = <String>[
    'بره مواعيد الشغل',
    'مفيش سيلز أونلاين',
    'أول رد على كل ليد',
  ];

  static const List<String> qualificationQuestions = <String>[
    'شقة ولا فيلا',
    'المنطقة',
    'الميزانية',
    'كاش ولا تقسيط',
  ];

  /// The conversation trial: each step adds lines to the chat.
  static const List<List<(String, bool)>> trialSteps = <List<(String, bool)>>[
    <(String, bool)>[('أهلًا بيك في سكنا. بتدور على شقة ولا فيلا؟', true)],
    <(String, bool)>[('شقة', false), ('تمام. في أي منطقة؟', true)],
    <(String, bool)>[
      ('التجمع الخامس', false),
      ('الميزانية في حدود كام؟', true),
    ],
    <(String, bool)>[
      ('حوالي 3 مليون', false),
      ('آخر سؤال: كاش ولا تقسيط؟', true),
    ],
    <(String, bool)>[
      ('تقسيط', false),
      ('ماشي، سلّمت بياناتك لسيلز وهيكلمك حالًا.', true),
    ],
  ];

  static const List<KnowledgeFile> files = <KnowledgeFile>[
    KnowledgeFile(
      name: 'قائمة الأسعار',
      size: '1.2 ميجا',
      uploadedAt: 'اترفع 12 نوفمبر',
    ),
    KnowledgeFile(
      name: 'بروشور سكنا 2',
      size: '4.8 ميجا',
      uploadedAt: 'اترفع 10 نوفمبر',
    ),
    KnowledgeFile(
      name: 'خطط السداد',
      size: '640 كيلو',
      uploadedAt: 'اترفع 8 نوفمبر',
    ),
    KnowledgeFile(
      name: 'مواصفات الوحدات',
      size: '980 كيلو',
      uploadedAt: 'اترفع 2 نوفمبر',
    ),
  ];

  static const List<KnowledgeQuestion> questions = <KnowledgeQuestion>[
    KnowledgeQuestion(
      question: 'في وحدات استلام فوري؟',
      answer: 'أيوه، في 12 وحدة جاهزة في سكنا 1.',
    ),
    KnowledgeQuestion(
      question: 'أقل مقدم كام؟',
      answer: 'المقدم بيبدأ من 10% وبيتقسم على 6 شهور.',
    ),
    KnowledgeQuestion(
      question: 'بتقبلوا كاش؟',
      answer: 'أيوه، والدفع الكاش ليه خصم 5%.',
    ),
  ];

  static const List<AssistantFeature> features = <AssistantFeature>[
    AssistantFeature(
      title: 'اقتراح رد',
      body: 'بيكتب رد جاهز والسيلز يعدّله أو يبعته زي ما هو.',
      enabled: true,
    ),
    AssistantFeature(
      title: 'تلخيص المحادثة',
      body: 'ملخص قصير لآخر الكلام قبل ما السيلز يرد.',
      enabled: true,
    ),
    AssistantFeature(
      title: 'ملء البيانات من الكلام',
      body: 'بيملا الميزانية والمنطقة لوحده من كلام العميل.',
      enabled: true,
    ),
    AssistantFeature(
      title: 'مهام مقترحة',
      body: 'بيقول للسيلز يعمل إيه بعد كده: مكالمة، معاينة، أو متابعة.',
      enabled: false,
    ),
    AssistantFeature(
      title: 'تحليل ملاحظات السيلز',
      body: 'بيقرا الملاحظات ويحدد إيجابية ولا سلبية.',
      enabled: true,
    ),
    AssistantFeature(
      title: 'جودة الرد',
      body: 'بينبّه المدير لو فيه ردود ناشفة أو متأخرة.',
      enabled: false,
    ),
  ];

  static const List<UsageFigure> figures = <UsageFigure>[
    UsageFigure(
      label: 'ردود بعتها الرد الآلي',
      value: '1,284',
      hint: 'الشهر ده',
    ),
    UsageFigure(
      label: 'عملاء أهّلهم وسلّمهم',
      value: '96',
      hint: 'من 1,284 محادثة',
    ),
    UsageFigure(
      label: 'ردود مقترحة اتبعتت',
      value: '742',
      hint: 'السيلز بعتها',
    ),
    UsageFigure(
      label: 'اتبعتت من غير تعديل',
      value: '68%',
      hint: 'من الردود المقترحة',
    ),
  ];
}

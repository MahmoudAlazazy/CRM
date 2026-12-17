import '../domain/workflow.dart';

/// Demo rules and the building blocks the guide lists.
abstract final class MockWorkflowData {
  static const List<WorkflowRule> rules = <WorkflowRule>[
    WorkflowRule(
      name: 'سؤال عن السعر',
      enabled: true,
      runs: 128,
      steps: <WorkflowStep>[
        WorkflowStep(
          kind: 'لما',
          title: 'رسالة جديدة',
          detail: 'أي رسالة واردة من عميل',
        ),
        WorkflowStep(
          kind: 'لو',
          title: 'الرسالة فيها "سعر" أو "بكام"',
          detail: 'الرسالة فيها كلمة "سعر" أو "بكام"',
        ),
        WorkflowStep(
          kind: 'اعمل',
          title: 'غيّر المرحلة لمؤهّل',
          detail: 'وضيف تاج "سأل عن السعر"',
        ),
        WorkflowStep(
          kind: 'اعمل',
          title: 'بلّغ السيلز',
          detail: 'إشعار للمسؤول عن العميل',
        ),
      ],
    ),
    WorkflowRule(
      name: 'متابعة بعد المعاينة',
      enabled: true,
      runs: 46,
      steps: <WorkflowStep>[
        WorkflowStep(
          kind: 'لما',
          title: 'خلصت معاينة',
          detail: 'بعد ميعاد المعاينة بساعة',
        ),
        WorkflowStep(
          kind: 'اعمل',
          title: 'ابعت رسالة متابعة',
          detail: 'قالب المتابعة بعد المعاينة',
        ),
      ],
    ),
    WorkflowRule(
      name: 'تحويل للرد الآلي بره المواعيد',
      enabled: true,
      runs: 312,
      steps: <WorkflowStep>[
        WorkflowStep(
          kind: 'لما',
          title: 'رسالة جديدة بره مواعيد الشغل',
          detail: 'بعد 6 بالليل وقبل 10 الصبح',
        ),
        WorkflowStep(
          kind: 'اعمل',
          title: 'حوّل للرد الآلي',
          detail: 'يسأل أسئلة التأهيل ويسلّم لسيلز',
        ),
      ],
    ),
    WorkflowRule(
      name: 'تقييم بعد التعاقد',
      enabled: false,
      runs: 0,
      steps: <WorkflowStep>[
        WorkflowStep(
          kind: 'لما',
          title: 'اتغيّرت المرحلة لتم التعاقد',
          detail: 'من أي مرحلة تانية',
        ),
        WorkflowStep(
          kind: 'اعمل',
          title: 'ابعت طلب تقييم',
          detail: 'رسالة فيها 5 نجوم',
        ),
      ],
    ),
  ];

  static const List<String> templates = <String>[
    'ترحيب بالليد الجديد',
    'متابعة بعد المعاينة',
    'تقييم بعد التعاقد',
    'تحويل للرد الآلي بره المواعيد',
  ];

  static const List<String> triggers = <String>[
    'رسالة جديدة',
    'مكالمة فايتة',
    'تغيير مرحلة',
    'ميعاد جديد',
    'ليد جديد',
  ];

  static const List<String> conditions = <String>[
    'الرسالة فيها كلمة',
    'الميزانية أكبر من',
    'المنطقة',
    'مفيش رد من 24 ساعة',
  ];

  static const List<String> actions = <String>[
    'غيّر المرحلة',
    'ضيف تاج',
    'بلّغ السيلز',
    'ابعت رسالة',
    'اعمل مهمة',
    'حوّل للرد الآلي',
  ];
}

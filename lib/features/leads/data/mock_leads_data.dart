import '../domain/lead.dart';
import '../domain/lead_profile.dart';

/// Raw demo content, kept in one place so screens never hardcode data.
abstract final class MockLeadsData {
  static const String mariamName = 'مريم عادل';
  static const String mariamId = 'lead-mariam';

  static const Lead mariamLead = Lead(
    id: mariamId,
    name: mariamName,
    initial: 'م',
    unitSummary: 'شقة · التجمع الخامس',
    sourceAndOwner: 'من الموقع · عمر حسن',
    budget: '4,8 مليون ج.م',
    stage: LeadStage.contacted,
    pipelineStage: 'تم التواصل',
    budgetValue: 4.8,
    daysInStage: 2,
  );

  static const List<Lead> leads = <Lead>[
    mariamLead,
    Lead(
      id: 'lead-ahmed',
      name: 'أحمد سامي',
      initial: 'أ',
      unitSummary: 'شقة · الشيخ زايد',
      sourceAndOwner: 'من الموقع · سلمى ناصر',
      budget: '3,2 مليون ج.م',
      stage: LeadStage.newLead,
      pipelineStage: 'جديد',
      budgetValue: 3.2,
      daysInStage: 1,
    ),
    Lead(
      id: 'lead-nada',
      name: 'ندي محمود',
      initial: 'ن',
      unitSummary: 'فيلا · طريق السويس',
      sourceAndOwner: 'إحالة · عمر حسن',
      budget: '8,5 مليون ج.م',
      stage: LeadStage.viewing,
      pipelineStage: 'معاينة',
      budgetValue: 8.5,
      daysInStage: 4,
    ),
    Lead(
      id: 'lead-youssef',
      name: 'يوسف بدر',
      initial: 'ي',
      unitSummary: 'شقة · بيت الوطن',
      sourceAndOwner: 'واتساب · سلمى ناصر',
      budget: '1,0 مليون ج.م',
      stage: LeadStage.negotiating,
      pipelineStage: 'تفاوض',
      budgetValue: 1.0,
      daysInStage: 6,
    ),
    Lead(
      id: 'lead-hana',
      name: 'هنا فتحي',
      initial: 'ه',
      unitSummary: 'شقة · بيت الوطن',
      sourceAndOwner: 'من الموقع · عمر حسن',
      budget: '5,2 مليون ج.م',
      stage: LeadStage.viewing,
      pipelineStage: 'تعاقد',
      budgetValue: 5.2,
      daysInStage: 3,
    ),
    Lead(
      id: 'lead-tarek',
      name: 'طارق سمير',
      initial: 'ط',
      unitSummary: 'فيلا · الشيخ زايد',
      sourceAndOwner: 'إحالة · سلمى ناصر',
      budget: '6,0 مليون ج.م',
      stage: LeadStage.contacted,
      pipelineStage: 'مؤهل',
      budgetValue: 6.0,
      daysInStage: 3,
    ),
    Lead(
      id: 'lead-salma',
      name: 'سلمى عادل',
      initial: 'س',
      unitSummary: 'شقة · التجمع الخامس',
      sourceAndOwner: 'واتساب · حازم فؤاد',
      budget: '3,6 مليون ج.م',
      stage: LeadStage.negotiating,
      pipelineStage: 'حجز',
      budgetValue: 3.6,
      daysInStage: 1,
    ),
  ];

  /// Number shown next to "نتائج" in the leads list.
  static const String resultsCount = '4';

  static const LeadProfile mariamProfile = LeadProfile(
    lead: mariamLead,
    heroSubtitle: 'طلب من الموقع · المسؤول: عمر حسن',
    facts: <LeadFact>[
      LeadFact(label: 'الموقع', value: 'التجمع الخامس'),
      LeadFact(label: 'الميزانية', value: 'لحد 4,8 مليون ج.م'),
      LeadFact(label: 'المساحة والنوع', value: 'شقة 140 م² فاخر'),
      LeadFact(label: 'الاستلام', value: 'خلال سنة'),
      LeadFact(label: 'طريقة السداد', value: 'تقسيط · مقدم 600 ألف'),
      LeadFact(label: 'القسط الشهري', value: 'لحد 35 ألف ج.م'),
    ],
    matchingUnitsSummary: '3 نتائج حسب طلب مريم',
    contactLog: <ContactLogEntry>[
      ContactLogEntry(title: 'مكالمة أولى', meta: 'عمر حسن · اليوم، 9:10 ص'),
      ContactLogEntry(title: 'طلب معاينة من الموقع', meta: 'الأمس، 4:30 م'),
    ],
  );
}

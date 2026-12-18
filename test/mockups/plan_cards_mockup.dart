import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/widgets/setup_header.dart';

/// Mockup only: three ways to draw the plan cards in signup, all on the light
/// sky look. Nothing here is wired into the app.

enum PlanDirection { hero, steps, table }

const Color kGold = Color(0xFFC9A227);
const Color kGoldSoft = Color(0xFFE7D3A1);
const Color kInk = Color(0xFF0B3B5A);
const Color kMuted = Color(0xFF4A7893);

class _Plan {
  const _Plan({
    required this.name,
    required this.monthly,
    required this.trialDays,
    required this.users,
    required this.leads,
    required this.messages,
    this.note,
  });

  final String name;
  final int monthly;
  final int trialDays;
  final String users;
  final String leads;
  final String messages;
  final String? note;
}

const List<_Plan> kPlans = <_Plan>[
  _Plan(name: 'تجربة', monthly: 0, trialDays: 30, users: '3 مستخدمين', leads: '500 عميل', messages: '500 رسالة'),
  _Plan(name: 'أساسي', monthly: 2500, trialDays: 14, users: '5 مستخدمين', leads: '2,000 عميل', messages: '5,000 رسالة'),
  _Plan(name: 'نمو', monthly: 5000, trialDays: 14, users: '15 مستخدم', leads: '10,000 عميل', messages: '20,000 رسالة', note: 'الأكثر اختيارًا'),
  _Plan(name: 'احترافي', monthly: 9000, trialDays: 14, users: 'بلا حد', leads: 'بلا حد', messages: 'بلا حد'),
];

class PlanCardsMockup extends StatelessWidget {
  const PlanCardsMockup({required this.direction, super.key});

  final PlanDirection direction;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.build(AppPalette.sky),
      child: Builder(
        builder: (BuildContext context) {
          AppColors.apply(AppPalette.sky);
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: <Widget>[
                const SetupHeader(
                  step: 8,
                  stepTitle: 'الباقات',
                  eyebrow: 'قبل الأخيرة',
                  title: 'اختار باقتك',
                  subtitle: 'تبدأ بتجربة، وتقدر تختار باقة مدفوعة دلوقتي أو بعدين.',
                ),
                Expanded(
                  child: switch (direction) {
                    PlanDirection.hero => const _HeroDirection(),
                    PlanDirection.steps => const _StepsDirection(),
                    PlanDirection.table => const _TableDirection(),
                  },
                ),
                _Footer(label: direction == PlanDirection.table ? 'متابعة' : 'التالي'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ A: hero ----

class _HeroDirection extends StatelessWidget {
  const _HeroDirection();

  @override
  Widget build(BuildContext context) {
    const _Plan chosen = _Plan(
      name: 'نمو',
      monthly: 5000,
      trialDays: 14,
      users: '15 مستخدم',
      leads: '10,000 عميل',
      messages: '20,000 رسالة',
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[Color(0xFF1F729E), Color(0xFF14587E)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(color: const Color(0xFF14587E).withValues(alpha: 0.32), blurRadius: 28, offset: const Offset(0, 14)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: kGoldSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'مختار',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w800, color: kInk),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'باقة ${chosen.name}',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  const Text(
                    '5000',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 46, height: 1, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6, right: 6),
                    child: Text(
                      'ج.م / شهر',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'تجربة ${chosen.trialDays} يوم قبل أي دفع',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: 18),
              Container(height: 1, color: Colors.white.withValues(alpha: 0.18)),
              const SizedBox(height: 14),
              for (final String line in <String>[chosen.users, chosen.leads, chosen.messages])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      Container(width: 5, height: 5, decoration: const BoxDecoration(color: kGold, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Text(line, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: Colors.white)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('قارن بالباقي', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: kInk)),
        const SizedBox(height: 12),
        for (final _Plan plan in kPlans)
          if (plan.name != chosen.name)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CompareRow(plan: plan),
            ),
      ],
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({required this.plan});

  final _Plan plan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCFE6F5)),
        boxShadow: <BoxShadow>[
          BoxShadow(color: kInk.withValues(alpha: 0.06), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 62,
            child: Text(plan.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: kInk)),
          ),
          Expanded(
            child: Text(
              '${plan.users} · ${plan.leads}',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: kMuted),
            ),
          ),
          Text(
            plan.monthly == 0 ? 'مجانًا' : '${plan.monthly} ج.م',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w900, color: kInk),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- B: steps ----

class _StepsDirection extends StatelessWidget {
  const _StepsDirection();

  @override
  Widget build(BuildContext context) {
    final List<_Plan> shown = <_Plan>[kPlans[1], kPlans[2]];
    const List<double> heights = <double>[300, 352];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('باقتين، فرق واحد واضح', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 4),
          Text('اسحب لليسار تشوف الاحترافي.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: kMuted)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < shown.length; i++)
                Padding(
                  padding: EdgeInsets.only(left: i == shown.length - 1 ? 0 : 12),
                  child: SizedBox(
                    width: 152,
                    height: heights[i],
                    child: _StepCard(plan: shown[i], selected: i == 1, lift: i == 1),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFCFE6F5)),
            ),
            child: Row(
              children: <Widget>[
                Container(width: 3, height: 34, color: kGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'الفرق بينهم: عدد المستخدمين وحد العملاء، والذكاء الاصطناعي في الاحترافي.',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.7, color: kMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.plan, required this.selected, required this.lift});

  final _Plan plan;
  final bool selected;
  final bool lift;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? kGold : const Color(0xFFCFE6F5), width: selected ? 1.6 : 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: kInk.withValues(alpha: lift ? 0.16 : 0.07),
            blurRadius: lift ? 26 : 12,
            offset: Offset(0, lift ? 14 : 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(plan.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
              const Spacer(),
              if (selected)
                const Icon(Icons.check_circle_rounded, size: 16, color: kGold),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            plan.monthly == 0 ? 'مجانًا' : '${plan.monthly}',
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 30, height: 1, fontWeight: FontWeight.w900, color: kInk),
          ),
          if (plan.monthly != 0)
            Text('ج.م / شهر', style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: kMuted)),
          const SizedBox(height: 10),
          Text('تجربة ${plan.trialDays} يوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: kMuted)),
          const SizedBox(height: 12),
          Container(height: 1, color: const Color(0xFFE3F0F9)),
          const SizedBox(height: 12),
          for (final String line in <String>[plan.users, plan.leads, plan.messages])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Text(line, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: kInk)),
            ),
          const Spacer(),
          if (selected)
            Container(
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: kGoldSoft, borderRadius: BorderRadius.circular(10)),
              child: const Text('مختار', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w800, color: kInk)),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- C: table ----

class _TableDirection extends StatelessWidget {
  const _TableDirection();

  @override
  Widget build(BuildContext context) {
    final List<_Plan> plans = <_Plan>[kPlans[0], kPlans[1], kPlans[2], kPlans[3]];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('مقارنة واحدة', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFCFE6F5)),
              boxShadow: <BoxShadow>[
                BoxShadow(color: kInk.withValues(alpha: 0.08), blurRadius: 18, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF6FF),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: 74),
                      for (final _Plan plan in plans)
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              Text(plan.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w900, color: kInk)),
                              const SizedBox(height: 2),
                              Text(
                                plan.monthly == 0 ? 'مجانًا' : '${plan.monthly}',
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: kMuted),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                _Row(label: 'التجربة', values: plans.map((_Plan p) => '${p.trialDays} يوم').toList()),
                _Row(label: 'المستخدمون', values: plans.map((_Plan p) => p.users).toList()),
                _Row(label: 'العملاء', values: plans.map((_Plan p) => p.leads).toList()),
                _Row(label: 'الرسائل', values: plans.map((_Plan p) => p.messages).toList()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: 74),
                      for (final _Plan plan in plans)
                        Expanded(
                          child: Center(
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: plan.name == 'نمو' ? kGold : Colors.transparent,
                                border: Border.all(color: plan.name == 'نمو' ? kGold : const Color(0xFFCFE6F5), width: 1.4),
                              ),
                              child: plan.name == 'نمو'
                                  ? const Icon(Icons.check_rounded, size: 12, color: Colors.white)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'السحب الأفقي بيتحرك بصف العناوين مع الصفوف.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: kMuted),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.values});

  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3F0F9))),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 74,
            child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: kMuted)),
          ),
          for (final String value in values)
            Expanded(
              child: Center(
                child: Text(
                  value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: kInk),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

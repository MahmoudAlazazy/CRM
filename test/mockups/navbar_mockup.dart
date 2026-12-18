import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';

/// Mockup only: the current bottom bar next to three options.
class NavBarMockup extends StatelessWidget {
  const NavBarMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('شريط التنقل السفلي', style: AppTypography.screenTitle),
              const SizedBox(height: 2),
              Text('الشكل الحالي، وتحته ثلاث اختيارات.', style: AppTypography.caption),
              const SizedBox(height: 14),
              const _Block(
                title: 'الحالي',
                note: '6 تابات · مفيش تاب بارز · المؤشر: حبة نعناعية خلف التاب',
                child: _CurrentBar(),
              ),
              const _Block(
                title: 'الاختيار أ — شريط نحيف',
                note: '5 تابات · مفيش تاب بارز · المؤشر: خط رفيع تحت الأيقونة',
                child: _SlimBar(),
              ),
              const _Block(
                title: 'الاختيار ب — تاب مركزي بارز',
                note: '5 تابات · فيه تاب بارز في النص (العملاء) · المؤشر: دايرة نعناعية',
                child: _RaisedBar(),
              ),
              const _Block(
                title: 'الاختيار ج — حبة ناعمة',
                note: '5 تابات · مفيش تاب بارز · المؤشر: حبة فاتحة حوالين التاب المفتوح',
                child: _PillBar(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.note, required this.child});

  final String title;
  final String note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.cardTitle),
          const SizedBox(height: 1),
          Text(note, style: AppTypography.caption.copyWith(fontSize: 10.5)),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    this.active = false,
    this.size = 20,
    this.labelSize = 9.5,
  });

  final String label;
  final IconData icon;
  final bool active;
  final double size;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          icon,
          size: size,
          color: active ? AppColors.secondary : AppColors.textMuted,
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: AppTypography.navLabel.copyWith(
            fontSize: labelSize,
            color: active ? AppColors.secondary : AppColors.textMuted,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _CurrentBar extends StatelessWidget {
  const _CurrentBar();

  @override
  Widget build(BuildContext context) {
    const List<(String, IconData)> items = <(String, IconData)>[
      ('الرئيسية', Icons.home_rounded),
      ('المحادثات', Icons.chat_bubble_outline_rounded),
      ('العملاء', Icons.people_rounded),
      ('الأجندة', Icons.event_outlined),
      ('التقارير', Icons.bar_chart_outlined),
      ('حسابي', Icons.person_outline_rounded),
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          for (int i = 0; i < items.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: i == 2 ? AppColors.navPill : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: _Tab(
                label: items[i].$1,
                icon: items[i].$2,
                active: i == 2,
              ),
            ),
        ],
      ),
    );
  }
}

class _SlimBar extends StatelessWidget {
  const _SlimBar();

  @override
  Widget build(BuildContext context) {
    const List<(String, IconData)> items = <(String, IconData)>[
      ('الرئيسية', Icons.home_rounded),
      ('المحادثات', Icons.chat_bubble_outline_rounded),
      ('العملاء', Icons.people_rounded),
      ('الأجندة', Icons.event_outlined),
      ('حسابي', Icons.person_outline_rounded),
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < items.length; i++)
            Expanded(
              child: Column(
                children: <Widget>[
                  _Tab(
                    label: items[i].$1,
                    icon: items[i].$2,
                    active: i == 2,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 16,
                    height: 2,
                    decoration: BoxDecoration(
                      color: i == 2 ? AppColors.secondary : Colors.transparent,
                      borderRadius: BorderRadius.circular(1),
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

class _RaisedBar extends StatelessWidget {
  const _RaisedBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(child: _Tab(label: 'الرئيسية', icon: Icons.home_outlined, active: false)),
          Expanded(child: _Tab(label: 'المحادثات', icon: Icons.chat_bubble_outline_rounded, active: false)),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -12),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.people_rounded,
                      size: 22,
                      color: AppColors.textOnPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'العملاء',
                    style: AppTypography.navLabel.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _Tab(label: 'الأجندة', icon: Icons.event_outlined, active: false)),
          Expanded(child: _Tab(label: 'حسابي', icon: Icons.person_outline_rounded, active: false)),
        ],
      ),
    );
  }
}

class _PillBar extends StatelessWidget {
  const _PillBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _Tab(label: 'الرئيسية', icon: Icons.home_outlined, active: false),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _Tab(label: 'المحادثات', icon: Icons.chat_bubble_outline_rounded, active: false),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.mintTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _Tab(label: 'العملاء', icon: Icons.people_rounded, active: true),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _Tab(label: 'الأجندة', icon: Icons.event_outlined, active: false),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _Tab(label: 'حسابي', icon: Icons.person_outline_rounded, active: false),
          ),
        ],
      ),
    );
  }
}

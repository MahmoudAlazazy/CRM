import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// One day inside the week strip.
class AgendaDay {
  const AgendaDay({
    required this.label,
    required this.name,
    required this.number,
  });

  /// Used to match an appointment's [dayLabel], e.g. "الخميس 17".
  final String label;
  final String name;
  final int number;
}

/// The seven days the strip shows, exactly as the approved design lists them.
const List<AgendaDay> agendaWeekDays = <AgendaDay>[
  AgendaDay(label: 'الأحد 13', name: 'أحد', number: 13),
  AgendaDay(label: 'الإثنين 14', name: 'إثنين', number: 14),
  AgendaDay(label: 'الثلاثاء 15', name: 'ثلاثاء', number: 15),
  AgendaDay(label: 'الأربعاء 16', name: 'أربعاء', number: 16),
  AgendaDay(label: 'الخميس 17', name: 'خميس', number: 17),
  AgendaDay(label: 'الجمعة 18', name: 'جمعة', number: 18),
  AgendaDay(label: 'السبت 19', name: 'سبت', number: 19),
];

/// Week switcher with the seven days under it.
class AgendaWeekStrip extends StatefulWidget {
  const AgendaWeekStrip({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  State<AgendaWeekStrip> createState() => _AgendaWeekStripState();
}

class _AgendaWeekStripState extends State<AgendaWeekStrip> {
  /// Whole weeks moved from the current one: the arrows change it, the days
  /// shift with it.
  int _weekOffset = 0;

  List<AgendaDay> get _days => agendaWeekDays
      .map(
        (AgendaDay day) => AgendaDay(
          label: '${day.name} ${day.number + _weekOffset * 7}',
          name: day.name,
          number: day.number + _weekOffset * 7,
        ),
      )
      .toList();

  void _shift(int weeks) => setState(() => _weekOffset += weeks);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _WeekArrow(
                icon: Icons.chevron_left_rounded,
                onTap: () => _shift(-1),
              ),
              Expanded(
                child: Text(
                  AppStrings.agendaWeekRange,
                  textAlign: TextAlign.center,
                  style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                ),
              ),
              _WeekArrow(
                icon: Icons.chevron_right_rounded,
                onTap: () => _shift(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              for (final AgendaDay day in _days)
                Expanded(
                  child: _DayCell(
                    day: day,
                    isActive: day.label == widget.selected,
                    onTap: () => widget.onSelect(day.label),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekArrow extends StatelessWidget {
  const _WeekArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 28,
          width: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 17, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isActive,
    required this.onTap,
  });

  final AgendaDay day;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isActive
        ? AppColors.textOnPrimary
        : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: isActive ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: <Widget>[
                Text(
                  day.name,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.number}',
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 13,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  height: 3,
                  width: 3,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.gold : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

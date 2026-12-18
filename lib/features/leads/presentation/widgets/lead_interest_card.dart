import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/lead_profile.dart';

/// "العميلة بتدور على إيه؟" as one compact strip: the project and the budget on
/// top, then the phone as a chip with a call icon, the unit type and the source
/// as small chips, and the stage as a badge. No large white card and no
/// label/value rows.
class LeadInterestCard extends StatelessWidget {
  const LeadInterestCard({required this.facts, super.key});

  final List<LeadFact> facts;

  String? _value(String label) {
    for (final LeadFact fact in facts) {
      if (fact.label == label) return fact.value;
    }
    return null;
  }

  /// A phone number or a plain figure reads left-to-right inside Arabic text.
  static bool _readsLtr(String value) =>
      RegExp(r'^[+\-0-9\s.,]+$').hasMatch(value.trim());

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();

    final String? project = _value('المشروع');
    final String? budget = _value('الميزانية');
    final String? phone = _value('الموبايل');
    final String? unit = _value('النوع') ?? _value('نوع الوحدة');
    final String? source = _value('المصدر');
    final String? stage = _value('المرحلة');
    final String? requirement = _value('الطلب');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: AppColors.neutralTint,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (project != null) ...<Widget>[
                Icon(Icons.apartment_rounded, size: 16, color: AppColors.secondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    project,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong.copyWith(fontSize: 14),
                  ),
                ),
              ] else
                const Spacer(),
              if (budget != null) ...<Widget>[
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: AppColors.divider,
                ),
                Directionality(
                  textDirection: _readsLtr(budget) ? TextDirection.ltr : TextDirection.rtl,
                  child: Text(
                    budget,
                    style: AppTypography.bodyStrong.copyWith(
                      fontSize: 14,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (phone != null)
                _Chip(
                  label: phone,
                  icon: Icons.call_outlined,
                  tint: AppColors.mintTint,
                  ltr: true,
                ),
              if (unit != null)
                _Chip(label: unit, icon: Icons.home_work_outlined),
              if (source != null) _Chip(label: source, icon: Icons.public_rounded),
              if (requirement != null)
                _Chip(label: requirement, icon: Icons.description_outlined),
              if (stage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    stage,
                    style: AppTypography.bodyStrong.copyWith(
                      fontSize: 12,
                      color: AppColors.textOnPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.icon, this.tint, this.ltr = false});

  final String label;
  final IconData icon;
  final Color? tint;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tint ?? AppColors.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: AppColors.secondary),
          const SizedBox(width: 6),
          Directionality(
            textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyStrong.copyWith(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

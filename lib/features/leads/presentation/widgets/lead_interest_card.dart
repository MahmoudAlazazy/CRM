import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/lead_profile.dart';

/// "العميلة بتدور على إيه؟" grid of label/value pairs.
class LeadInterestCard extends StatelessWidget {
  const LeadInterestCard({required this.facts, super.key});

  final List<LeadFact> facts;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < facts.length; index += 2) {
      final LeadFact right = facts[index];
      final LeadFact? left = index + 1 < facts.length ? facts[index + 1] : null;
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: AppSpacing.sm));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _FactCell(fact: right)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: left == null
                  ? const SizedBox.shrink()
                  : _FactCell(fact: left),
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.interestTitle,
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 14),
          ...rows,
        ],
      ),
    );
  }
}

class _FactCell extends StatelessWidget {
  const _FactCell({required this.fact});

  final LeadFact fact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(fact.label, style: AppTypography.caption.copyWith(fontSize: 10.5)),
        const SizedBox(height: 1),
        Text(
          fact.value,
          style: AppTypography.bodyStrong.copyWith(fontSize: 12.5),
        ),
      ],
    );
  }
}

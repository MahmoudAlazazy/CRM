import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/lead.dart';
import '../../domain/pipeline.dart';

/// One kanban lane: a fixed header with count and value, then its own
/// vertically scrolling list of cards.
class PipelineColumnView extends StatelessWidget {
  const PipelineColumnView({required this.column, this.onCardTap, super.key});

  static const double laneWidth = 280;

  final PipelineColumn column;
  final ValueChanged<Lead>? onCardTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: laneWidth,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.neutralTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    column.stage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong.copyWith(
                      color: AppColors.textOnPrimary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${ArabicDigits.of(column.count)} · ${column.totalValueLabel}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textOnPrimaryMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: column.leads.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (BuildContext context, int index) =>
                  _LeadCard(lead: column.leads[index], onTap: onCardTap),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, this.onTap});

  final Lead lead;
  final ValueChanged<Lead>? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          onTap: onTap == null ? null : () => onTap!(lead),
          borderRadius: AppRadius.cardBorder,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        lead.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${ArabicDigits.of(lead.daysInStage)} '
                      '${AppStrings.daysInStagePrefix}',
                      style: AppTypography.caption.copyWith(fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  lead.unitSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Text(lead.budget, style: AppTypography.amount),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        lead.sourceAndOwner,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

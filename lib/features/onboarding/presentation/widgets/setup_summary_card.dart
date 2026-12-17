import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// One row of the setup summary.
class SummaryEntry {
  const SummaryEntry({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

/// What the setup produced, listed before opening the workspace.
class SetupSummaryCard extends StatelessWidget {
  const SetupSummaryCard({required this.entries, super.key});

  final List<SummaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.readyCardTitle,
            style: AppTypography.cardTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 6),
          for (int index = 0; index < entries.length; index++)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Column(
                children: <Widget>[
                  if (index > 0)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.divider,
                      ),
                    ),
                  _SummaryTile(entry: entries[index]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.entry});

  final SummaryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          height: 34,
          width: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.mintTint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(entry.icon, size: 17, color: AppColors.secondary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                entry.label,
                style: AppTypography.bodyStrong.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 2),
              Text(
                entry.value,
                style: AppTypography.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

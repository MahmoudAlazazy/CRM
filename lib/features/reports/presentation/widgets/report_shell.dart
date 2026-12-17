import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_status_chip.dart';

/// Shared frame for every report: the three filters and the export button.
class ReportFilters extends StatelessWidget {
  const ReportFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final String filter in AppStrings.reportFilters)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.chipBorder,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      filter,
                      style: AppTypography.caption.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AppOutlinedButton(
          label: AppStrings.reportExport,
          icon: Icons.download_rounded,
          onPressed: () {},
        ),
      ],
    );
  }
}

/// Section title used inside a report.
class ReportSection extends StatelessWidget {
  const ReportSection({required this.title, this.trailing, super.key});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: AppTypography.sectionTitle.copyWith(fontSize: 14),
            ),
          ),
          if (trailing != null)
            AppStatusChip(
              label: trailing!,
              background: AppColors.mintChip,
              foreground: AppColors.accent,
            ),
        ],
      ),
    );
  }
}

/// One label/value row used by several reports.
class ReportRow extends StatelessWidget {
  const ReportRow({
    required this.label,
    required this.value,
    this.hint,
    super.key,
  });

  final String label;
  final String value;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: AppTypography.caption.copyWith(fontSize: 11),
                ),
                if (hint != null)
                  Text(
                    hint!,
                    style: AppTypography.caption.copyWith(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.captionStrong.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

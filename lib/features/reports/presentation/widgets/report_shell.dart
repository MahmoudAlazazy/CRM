import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_status_chip.dart';

/// Shared frame for every report: the three filters and the export button.
class ReportFilters extends StatelessWidget {
  const ReportFilters({required this.csvRows, super.key});

  /// The rows the report shows, in the order they appear: what the export
  /// writes, so the file matches the screen.
  final List<List<String>> csvRows;

  Future<void> _export(BuildContext context) async {
    final String csv = csvRows
        .map((List<String> row) => row.map(_cell).join(','))
        .join('\n');
    final String stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    try {
      // A folder the user can find, then the share sheet so the file can be
      // saved or sent somewhere real.
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/report-$stamp.csv');
      await file.writeAsString('\uFEFF$csv', flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path, mimeType: 'text/csv')],
          subject: 'تقرير سكنا',
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نعمل ملف التقرير دلوقتي.')),
      );
    }
  }

  /// A CSV cell: quoted when it carries a comma, a quote or a newline.
  static String _cell(String value) {
    final String clean = value.replaceAll('"', '""');
    return clean.contains(',') || clean.contains('"') || clean.contains('\n')
        ? '"$clean"'
        : clean;
  }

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
          onPressed: () => _export(context),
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

/// Compact table used by the reports that list people with several numbers.
class ReportTable extends StatelessWidget {
  const ReportTable({
    required this.nameHead,
    required this.heads,
    required this.rows,
    super.key,
  });

  final String nameHead;
  final List<String> heads;
  final List<(String, List<String>)> rows;

  @override
  Widget build(BuildContext context) {
    final TextStyle headStyle = AppTypography.caption.copyWith(
      fontSize: 9.5,
      color: AppColors.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(flex: 3, child: Text(nameHead, style: headStyle)),
            for (final String head in heads)
              Expanded(
                flex: 2,
                child: Text(
                  head,
                  textAlign: TextAlign.center,
                  style: headStyle,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i != 0)
            Container(height: 1, color: AppColors.border.withValues(alpha: 0.6)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: Text(
                    rows[i].$1,
                    style: AppTypography.captionStrong.copyWith(fontSize: 10.5),
                  ),
                ),
                for (final String value in rows[i].$2)
                  Expanded(
                    flex: 2,
                    child: Text(
                      value,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(fontSize: 10.5),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

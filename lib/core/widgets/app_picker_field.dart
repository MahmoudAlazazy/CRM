import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Label + read-only field that opens a picker, with a chevron on the end.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    this.label,
    required this.value,
    required this.hint,
    this.onTap,
    this.labelGap = 13,
    this.height = AppSpacing.fieldHeight - 4,
    super.key,
  });

  final String? label;
  final String value;
  final String hint;
  final VoidCallback? onTap;
  final double labelGap;

  /// The field box height. A picker standing next to a text field passes the
  /// same value, so a row of two fields lines up exactly.
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = value.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: AppTypography.label),
          SizedBox(height: labelGap),
        ],
        Material(
          color: AppColors.surface,
          borderRadius: AppRadius.fieldBorder,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.fieldBorder,
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: AppRadius.fieldBorder,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      isEmpty ? hint : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: isEmpty
                          ? AppTypography.fieldHint
                          : AppTypography.field,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

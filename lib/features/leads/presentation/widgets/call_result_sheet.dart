import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon_button.dart';

/// Opens the call result bottom sheet for [leadName].
Future<void> showCallResultSheet(
  BuildContext context, {
  required String leadName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    barrierColor: AppColors.primary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
    builder: (BuildContext sheetContext) => CallResultSheet(
      leadName: leadName,
      bottomInset: MediaQuery.paddingOf(context).bottom,
    ),
  );
}

/// Screen 5: the call result sheet.
class CallResultSheet extends StatefulWidget {
  const CallResultSheet({
    required this.leadName,
    required this.bottomInset,
    super.key,
  });

  final String leadName;

  /// Home-indicator inset, taken from the screen that opens the sheet.
  final double bottomInset;

  @override
  State<CallResultSheet> createState() => _CallResultSheetState();
}

class _CallResultSheetState extends State<CallResultSheet> {
  static const List<String> _outcomes = <String>[
    AppStrings.outcomeAnswered,
    AppStrings.outcomeNoAnswer,
    AppStrings.outcomeInvalidNumber,
  ];

  static const List<String> _followUps = <String>[
    AppStrings.followUpTomorrow,
    AppStrings.followUpWeek,
    AppStrings.followUpCustomDate,
  ];

  String _outcome = AppStrings.outcomeAnswered;
  String _followUp = AppStrings.followUpTomorrow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 12),
          Center(
            child: Container(
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              20,
              AppSpacing.page,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            AppStrings.callResultTitle,
                            textAlign: TextAlign.start,
                            style: AppTypography.sheetTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.callResultSubtitle(widget.leadName),
                            textAlign: TextAlign.start,
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppRoundIconButton(
                      icon: Icons.close_rounded,
                      size: 36,
                      background: AppColors.surface,
                      foreground: AppColors.textPrimary,
                      border: AppColors.border,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.infoRow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.phone_in_talk_outlined,
                        size: 15,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppStrings.callResultHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  AppStrings.callResultQuestion,
                  textAlign: TextAlign.start,
                  style: AppTypography.label,
                ),
                const SizedBox(height: 5),
                _ChoiceRow(
                  options: _outcomes,
                  selected: _outcome,
                  onSelected: (String value) =>
                      setState(() => _outcome = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    const Text(
                      AppStrings.callFollowUpQuestion,
                      style: AppTypography.label,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.optionalLabel,
                      style: AppTypography.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _ChoiceRow(
                  options: _followUps,
                  selected: _followUp,
                  onSelected: (String value) =>
                      setState(() => _followUp = value),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 47,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.fieldBorder,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    style: AppTypography.field,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: AppStrings.noteHint,
                      hintStyle: AppTypography.fieldHint.copyWith(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                AppPrimaryButton(
                  label: AppStrings.saveResult,
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int index = 0; index < options.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _ChoiceChip(
              label: options[index],
              isSelected: options[index] == selected,
              onTap: () => onSelected(options[index]),
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.mint : AppColors.surface,
      borderRadius: AppRadius.chipBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chipBorder,
        child: Container(
          height: AppSpacing.chipHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: AppRadius.chipBorder,
            border: Border.all(
              color: isSelected ? AppColors.secondary : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodyStrong.copyWith(
              fontSize: 12.5,
              color: isSelected ? AppColors.secondary : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

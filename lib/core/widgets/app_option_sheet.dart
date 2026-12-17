import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';

/// One selectable row inside [showAppOptionSheet].
class AppOption {
  const AppOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });

  final String value;
  final String label;
  final String? subtitle;
  final IconData? icon;
}

/// Generic picker used by the conversation actions (stage, assign, assistant,
/// snooze, close reason, canned replies). Returns the chosen value or null.
Future<String?> showAppOptionSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<AppOption> options,
  String? confirmLabel,
  String? selectedValue,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    barrierColor: AppColors.primary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
    builder: (BuildContext sheetContext) => _ChatOptionSheet(
      title: title,
      subtitle: subtitle,
      options: options,
      confirmLabel: confirmLabel,
      selectedValue: selectedValue,
    ),
  );
}

class _ChatOptionSheet extends StatefulWidget {
  const _ChatOptionSheet({
    required this.title,
    required this.options,
    this.subtitle,
    this.confirmLabel,
    this.selectedValue,
  });

  final String title;
  final String? subtitle;
  final List<AppOption> options;
  final String? confirmLabel;
  final String? selectedValue;

  @override
  State<_ChatOptionSheet> createState() => _ChatOptionSheetState();
}

class _ChatOptionSheetState extends State<_ChatOptionSheet> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedValue;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 10),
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
              16,
              AppSpacing.page,
              12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  widget.title,
                  textAlign: TextAlign.start,
                  style: AppTypography.sheetTitle.copyWith(fontSize: 18),
                ),
                if (widget.subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.start,
                    style: AppTypography.caption,
                  ),
                ],
                const SizedBox(height: 12),
                for (final AppOption option in widget.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: _OptionRow(
                      option: option,
                      isSelected: _selected == option.value,
                      onTap: () {
                        if (widget.confirmLabel == null) {
                          Navigator.of(context).pop(option.value);
                          return;
                        }
                        setState(() => _selected = option.value);
                      },
                    ),
                  ),
                if (widget.confirmLabel != null) ...<Widget>[
                  const SizedBox(height: 6),
                  AppPrimaryButton(
                    label: widget.confirmLabel!,
                    onPressed: _selected == null
                        ? null
                        : () => Navigator.of(context).pop(_selected),
                  ),
                ],
                const SizedBox(height: 2),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    AppStrings.cancelAction,
                    style: AppTypography.bodyStrong.copyWith(
                      color: AppColors.textSecondary,
                    ),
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

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AppOption option;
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: AppRadius.chipBorder,
            border: Border.all(
              color: isSelected ? AppColors.secondary : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              if (option.icon != null) ...<Widget>[
                Icon(option.icon, size: 17, color: AppColors.secondary),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      option.label,
                      style: AppTypography.bodyStrong.copyWith(
                        color: isSelected
                            ? AppColors.secondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (option.subtitle != null)
                      Text(
                        option.subtitle!,
                        style: AppTypography.caption.copyWith(fontSize: 10.5),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.secondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

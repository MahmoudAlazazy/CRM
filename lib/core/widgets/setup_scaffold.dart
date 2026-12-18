import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';

/// Frame shared by the setup screens: green header, scrolling body and a
/// fixed footer action with the design-preview note.
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    required this.header,
    required this.children,
    required this.footerLabel,
    required this.onFooter,
    this.footerLoading = false,
    super.key,
  });

  final Widget header;
  final List<Widget> children;
  final String footerLabel;
  final VoidCallback onFooter;

  /// While the step's work is in flight the action is disabled and shows a spinner.
  final bool footerLoading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          header,
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                12,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final Widget child in children)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: child,
                    ),
                ],
              ),
            ),
          ),
          _SetupFooter(
            label: footerLabel,
            onPressed: onFooter,
            isLoading: footerLoading,
          ),
        ],
      ),
    );
  }
}

class _SetupFooter extends StatelessWidget {
  const _SetupFooter({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xs,
        AppSpacing.page,
        bottomInset > 12 ? bottomInset - 12 : AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppPrimaryButton(
            label: label,
            onPressed: onPressed,
            isLoading: isLoading,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.setupPreviewNote,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

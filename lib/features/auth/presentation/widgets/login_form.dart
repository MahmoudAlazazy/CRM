import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';

/// The sign-in form under the hero.
///
/// Vertical gaps follow the approved design pixel for pixel.
class LoginForm extends StatelessWidget {
  const LoginForm({required this.onSubmit, this.onRegister, super.key});

  final VoidCallback onSubmit;

  /// Opens the company setup flow.
  final VoidCallback? onRegister;

  static const double _gapBeforeEmail = 9;
  static const double _gapBetweenFields = 12;
  static const double _gapBeforeButton = 6;
  static const double _gapBeforeForgot = 10;
  static const double _gapBeforeRegister = 8;
  static const double _gapBeforeNotice = 14;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          AppStrings.loginTitle,
          textAlign: TextAlign.start,
          style: AppTypography.screenTitle,
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text(
          AppStrings.loginSubtitle,
          textAlign: TextAlign.start,
          style: AppTypography.body,
        ),
        const SizedBox(height: _gapBeforeEmail),
        const AppTextField(
          label: AppStrings.emailLabel,
          hint: AppStrings.emailHint,
          leadingIcon: Icons.mail_outline_rounded,
        ),
        const SizedBox(height: _gapBetweenFields),
        const AppTextField(
          label: AppStrings.passwordLabel,
          hint: AppStrings.passwordHint,
          obscureText: true,
          leadingIcon: Icons.lock_outline_rounded,
          trailing: Icon(
            Icons.visibility_outlined,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: _gapBeforeButton),
        AppPrimaryButton(label: AppStrings.loginAction, onPressed: onSubmit),
        const SizedBox(height: _gapBeforeForgot),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
            foregroundColor: AppColors.secondary,
          ),
          child: Text(
            AppStrings.forgotPassword,
            style: AppTypography.button.copyWith(
              fontSize: 14,
              color: AppColors.secondary,
            ),
          ),
        ),
        const SizedBox(height: _gapBeforeRegister),
        AppOutlinedButton(
          label: AppStrings.registerCompany,
          onPressed: onRegister,
        ),
        const SizedBox(height: _gapBeforeNotice),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.verified_user_outlined,
              size: 14,
              color: AppColors.textMuted,
            ),
            SizedBox(width: 5),
            Flexible(
              child: Text(
                AppStrings.demoNotice,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

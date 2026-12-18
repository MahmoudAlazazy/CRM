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
class LoginForm extends StatefulWidget {
  const LoginForm({
    required this.onSubmit,
    this.onRegister,
    this.onForgotPassword,
    this.errorText,
    super.key,
  });

  final void Function(String email, String password) onSubmit;

  /// Shown under the button when the credentials are rejected.
  final String? errorText;

  /// Opens the company setup flow.
  final VoidCallback? onRegister;

  /// Opens the forgot-password flow.
  final VoidCallback? onForgotPassword;

  static const double _gapBeforeEmail = 9;
  static const double _gapBetweenFields = 12;
  static const double _gapBeforeButton = 6;
  static const double _gapBeforeForgot = 10;
  static const double _gapBeforeRegister = 8;
  static const double _gapBeforeNotice = 14;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          AppStrings.loginTitle,
          textAlign: TextAlign.start,
          style: AppTypography.screenTitle,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          AppStrings.loginSubtitle,
          textAlign: TextAlign.start,
          style: AppTypography.body,
        ),
        const SizedBox(height: LoginForm._gapBeforeEmail),
        AppTextField(
          label: AppStrings.emailLabel,
          hint: AppStrings.emailHint,
          leadingIcon: Icons.mail_outline_rounded,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: LoginForm._gapBetweenFields),
        AppTextField(
          label: AppStrings.passwordLabel,
          hint: AppStrings.passwordHint,
          obscureText: true,
          leadingIcon: Icons.lock_outline_rounded,
          controller: _password,
          trailing: Icon(
            Icons.visibility_outlined,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: LoginForm._gapBeforeButton),
        AppPrimaryButton(
          label: AppStrings.loginAction,
          onPressed: () => widget.onSubmit(_email.text, _password.text),
        ),
        if (widget.errorText != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              color: AppColors.danger,
            ),
          ),
        ],
        const SizedBox(height: LoginForm._gapBeforeForgot),
        TextButton(
          onPressed: widget.onForgotPassword,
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
        const SizedBox(height: LoginForm._gapBeforeRegister),
        AppOutlinedButton(
          label: AppStrings.registerCompany,
          onPressed: widget.onRegister,
        ),
        const SizedBox(height: LoginForm._gapBeforeNotice),
        Row(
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

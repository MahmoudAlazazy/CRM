import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/setup_header.dart';
import '../../../core/widgets/setup_scaffold.dart';
import '../data/api_password_reset_repository.dart';
import '../domain/usecases/request_password_reset.dart';
import 'reset_password_screen.dart';

/// Forgot password, step one: the address the code should go to.
///
/// The server answers the same thing whether the address exists or not, and the
/// screen repeats that answer as it comes, so this page never reveals which
/// addresses have accounts.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();
  bool _sending = false;
  String? _notice;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = AppStrings.forgotEmailInvalid);
      return;
    }
    final RequestPasswordReset? useCase =
        AppScope.of(context).requestPasswordReset;
    if (useCase == null) {
      setState(() => _error = AppStrings.forgotUnavailable);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _notice = null;
    });
    try {
      final PasswordResetRequestResult result = await useCase(email);
      if (!mounted) return;
      setState(() => _notice = result.message);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResetPasswordScreen(
            email: email,
            delivery: result.delivery,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        eyebrow: AppStrings.forgotEyebrow,
        title: AppStrings.forgotTitle,
        subtitle: AppStrings.forgotSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.forgotAction,
      footerLoading: _sending,
      onFooter: _send,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTextField(
                label: AppStrings.emailLabel,
                hint: AppStrings.emailHint,
                leadingIcon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(AppStrings.forgotHint, style: AppTypography.caption),
            ],
          ),
        ),
        if (_notice != null)
          Text(
            _notice!,
            style: AppTypography.caption.copyWith(color: AppColors.primary),
          ),
        if (_error != null)
          Text(
            _error!,
            style: AppTypography.caption.copyWith(color: AppColors.danger),
          ),
      ],
    );
  }
}

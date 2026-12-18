import 'dart:async';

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
import '../domain/usecases/reset_password.dart';

/// Forgot password, step two: the six-digit code and the new password.
///
/// A successful reset signs every old session out on the server, so the screen
/// goes back to sign-in and asks for the new password there.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.email,
    this.delivery,
    super.key,
  });

  final String email;

  /// How the code left the server, so a sandbox-only delivery is said out loud.
  final PasswordResetDelivery? delivery;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _saving = false;
  String? _error;
  String? _info;
  int _resendIn = 60;
  Timer? _ticker;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _ticker?.cancel();
    _resendIn = 60;
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendIn <= 1) {
        timer.cancel();
        setState(() => _resendIn = 0);
        return;
      }
      setState(() => _resendIn -= 1);
    });
  }

  /// A fresh code: the server keeps its own limit (five requests per five
  /// minutes per address), so a refusal is shown as the wait it asks for.
  Future<void> _resend() async {
    final RequestPasswordReset? useCase =
        AppScope.of(context).requestPasswordReset;
    if (useCase == null) {
      setState(() => _error = AppStrings.forgotUnavailable);
      return;
    }
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      final PasswordResetRequestResult result = await useCase(widget.email);
      if (!mounted) return;
      setState(() => _info = result.delivery == PasswordResetDelivery.sent
          ? AppStrings.resetResent
          : result.message);
      _startCountdown();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_code.text.trim().length != 6) return AppStrings.resetCodeInvalid;
    if (_password.text.length < 8) return AppStrings.resetPasswordShort;
    if (!_password.text.contains(RegExp('[A-Za-z]')) ||
        !_password.text.contains(RegExp('[0-9]'))) {
      return AppStrings.resetPasswordWeak;
    }
    if (_password.text != _confirm.text) return AppStrings.resetPasswordMismatch;
    return null;
  }

  Future<void> _save() async {
    final String? problem = _validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final ResetPassword? useCase = AppScope.of(context).resetPassword;
    if (useCase == null) {
      setState(() => _error = AppStrings.forgotUnavailable);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await useCase(
        email: widget.email,
        code: _code.text.trim(),
        newPassword: _password.text,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text(AppStrings.resetDoneTitle),
          content: const Text(AppStrings.resetDoneBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.resetDoneAction),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        eyebrow: AppStrings.resetEyebrow,
        title: AppStrings.resetTitle,
        subtitle: AppStrings.resetSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.resetAction,
      footerLoading: _saving,
      onFooter: _save,
      children: <Widget>[
        if (widget.delivery == PasswordResetDelivery.sandbox)
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppRadius.fieldBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              AppStrings.forgotSandboxNotice,
              style: AppTypography.caption,
            ),
          ),
        if (widget.delivery == PasswordResetDelivery.failed)
          Text(
            AppStrings.forgotDeliveryFailed,
            style: AppTypography.caption.copyWith(color: AppColors.danger),
          ),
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
              Text(
                '${AppStrings.resetSentTo} ${widget.email}',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: AppStrings.resetCodeLabel,
                hint: '000000',
                leadingIcon: Icons.pin_outlined,
                controller: _code,
                keyboardType: TextInputType.number,
                onChanged: (String value) {
                  final String digits = value.replaceAll(RegExp('[^0-9]'), '');
                  if (digits.length > 6) {
                    _code.text = digits.substring(0, 6);
                    _code.selection =
                        TextSelection.collapsed(offset: _code.text.length);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: AppStrings.resetPasswordLabel,
                hint: '••••••••',
                leadingIcon: Icons.lock_outline_rounded,
                controller: _password,
                obscureText: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: AppStrings.resetConfirmLabel,
                hint: '••••••••',
                leadingIcon: Icons.lock_outline_rounded,
                controller: _confirm,
                obscureText: true,
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: (_resendIn > 0 || _resending) ? null : _resend,
            child: Text(
              _resendIn > 0
                  ? AppStrings.resetResendIn(_resendIn)
                  : AppStrings.resetResend,
              style: AppTypography.button.copyWith(
                fontSize: 13,
                color: _resendIn > 0
                    ? AppColors.textMuted
                    : AppColors.secondary,
              ),
            ),
          ),
        ),
        if (_info != null)
          Text(
            _info!,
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

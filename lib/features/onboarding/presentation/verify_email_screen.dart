import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/setup_header.dart';
import '../../../core/widgets/setup_scaffold.dart';
import '../../auth/presentation/login_screen.dart';
import '../domain/onboarding_draft.dart';
import '../domain/signup_start.dart';
import '../domain/usecases/resend_signup.dart';
import '../domain/usecases/verify_signup.dart';

/// The last thing signup asks: the code that was mailed to the address typed in
/// step one. Nothing exists on the server until this code comes back, so a
/// wrong or expired code simply leaves the person here with a way to get a new one.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    required this.draft,
    required this.verificationId,
    this.sandbox = false,
    super.key,
  });

  final OnboardingDraft draft;
  final String verificationId;

  /// True when the mailer cannot reach this address yet (no verified domain).
  final bool sandbox;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final TextEditingController _code = TextEditingController();
  bool _checking = false;
  bool _resending = false;
  String? _error;
  String? _info;
  int _resendIn = 60;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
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

  Future<void> _confirm() async {
    if (_code.text.trim().length != 6) {
      setState(() => _error = AppStrings.verifyCodeInvalid);
      return;
    }
    final VerifySignup? useCase = AppScope.of(context).verifySignup;
    if (useCase == null) {
      setState(() => _error = AppStrings.verifyUnavailable);
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await useCase(
        verificationId: widget.verificationId,
        code: _code.text.trim(),
      );
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    final ResendSignup? useCase = AppScope.of(context).resendSignup;
    if (useCase == null) {
      setState(() => _error = AppStrings.verifyUnavailable);
      return;
    }
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      final SignupStart result = await useCase(widget.verificationId);
      if (!mounted) return;
      setState(() => _info = result.message);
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
  Widget build(BuildContext context) {
    // The colours of these children are captured while this build runs, which is
    // before SetupScaffold's initState applies the setup palette. Applying it
    // here first keeps the whole screen on one palette instead of two.
    AppColors.apply(AppPalette.sky);
    return SetupScaffold(
      header: SetupHeader(
        eyebrow: AppStrings.verifyEyebrow,
        title: AppStrings.verifyTitle,
        subtitle: '',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.verifyAction,
      footerLoading: _checking,
      onFooter: _confirm,
      children: <Widget>[
        if (widget.sandbox)
          const AppInfoPanel(
            icon: Icons.info_outline_rounded,
            title: AppStrings.verifySandboxNote,
          ),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${AppStrings.verifySentTo} ${widget.draft.workEmail}',
                style: AppTypography.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              AppTextField(
                label: AppStrings.verifyCodeLabel,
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
              const SizedBox(height: 10),
              Text(
                AppStrings.verifyHint,
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textMuted,
                ),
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
                  ? AppStrings.verifyResendIn(_resendIn)
                  : AppStrings.verifyResend,
              style: AppTypography.button.copyWith(
                fontSize: 13,
                color:
                    _resendIn > 0 ? AppColors.textMuted : AppColors.secondary,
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

import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/building_pattern.dart';
import '../../onboarding/presentation/register_screen.dart';
import '../presentation/session_controller.dart';
import 'forgot_password_screen.dart';
import 'landing_screen.dart';
import 'widgets/login_form.dart';

/// Screen 1: sign in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _error;

  Future<void> _submit(String email, String password) async {
    final SessionController session = AppScope.sessionOf(context);
    final String? error = await session.signInWith(email, password);
    if (!mounted) {
      return;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _error = null);
    _openHome(context);
  }

  void _openRegister(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RegisterScreen()));
  }

  void _openForgotPassword(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ForgotPasswordScreen()),
    );
  }

  void _openHome(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => landingScreenFor(session.session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _LoginHero(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  LoginForm(
                    onSubmit: _submit,
                    onRegister: () => _openRegister(context),
                    onForgotPassword: () => _openForgotPassword(context),
                    errorText: _error,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.headerBottom,
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            left: 0,
            bottom: 0,
            child: BuildingPattern(size: Size(214, 158)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              topInset + AppSpacing.xs,
              AppSpacing.page,
              89,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  AppStrings.loginWorkspace,
                  textAlign: TextAlign.start,
                  style: AppTypography.eyebrow,
                ),
                SizedBox(height: 10),
                Text(
                  '${AppStrings.loginHeadlineFirst}\n${AppStrings.loginHeadlineSecond}',
                  textAlign: TextAlign.start,
                  style: AppTypography.display,
                ),
                SizedBox(height: 8),
                Text(
                  AppStrings.loginHeroSubtitle,
                  textAlign: TextAlign.start,
                  style: AppTypography.bodyOnPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

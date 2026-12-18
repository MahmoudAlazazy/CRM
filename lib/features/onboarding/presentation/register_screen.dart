import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/setup_header.dart';
import '../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/setup_options.dart';
import 'company_screen.dart';

/// Setup step 1 of 7: the account itself.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({this.onSignIn, super.key});

  /// Shown under the form; falls back to closing the screen.
  final VoidCallback? onSignIn;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();

  Future<SetupOptions>? _options;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _options ??= AppScope.of(context).getSetupOptions();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Each step checks its own fields: this one holds the free-text account data,
  /// so it is the only place that can be wrong before the server is involved.
  String? _validate() {
    if (_name.text.trim().length < 2) {
      return 'اكتب اسمك بالكامل.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(_email.text.trim())) {
      return 'اكتب بريد شغل صحيح.';
    }
    if (_phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 8) {
      return 'اكتب رقم موبايل صحيح.';
    }
    if (_password.text.length < 8) {
      return 'كلمة المرور ٨ أحرف على الأقل.';
    }
    return null;
  }

  Future<void> _openCompany(SetupOptions options) async {
    final String? problem = _validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    final OnboardingDraft draft = OnboardingDraft(
      ownerName: _name.text.trim(),
      workEmail: _email.text.trim(),
      phone: _phone.text.trim(),
      password: _password.text,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CompanyScreen(draft: draft, options: options),
      ),
    );
  }

  void _signIn() {
    if (widget.onSignIn != null) {
      widget.onSignIn!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SetupOptions>(
      future: _options,
      builder: (BuildContext context, AsyncSnapshot<SetupOptions> snapshot) {
        final SetupOptions? options = snapshot.data;
        if (options == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
          );
        }
        return SetupScaffold(
          header: const SetupHeader(
            step: 1,
            stepTitle: AppStrings.registerStepTitle,
            eyebrow: AppStrings.registerEyebrow,
            title: AppStrings.registerTitle,
            subtitle: AppStrings.registerSubtitle,
            topAction: _LanguagePill(),
          ),
          footerLabel: AppStrings.registerAction,
          onFooter: () => _openCompany(options),
          children: <Widget>[
            _RegisterCard(
              name: _name,
              email: _email,
              phone: _phone,
              password: _password,
            ),
            if (_error != null)
              AppInfoPanel(icon: Icons.error_outline_rounded, title: _error!),
            const AppInfoPanel(
              icon: Icons.verified_user_outlined,
              title: AppStrings.registerTrialPanel,
            ),
            Center(
              child: TextButton(
                onPressed: _signIn,
                child: Text(
                  AppStrings.registerHaveAccount,
                  style: AppTypography.bodyStrong.copyWith(
                    fontSize: 12.5,
                    color: AppColors.sandText,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.headerDivider),
      ),
      child: Text(
        AppStrings.languagePill,
        style: AppTypography.chip.copyWith(
          color: AppColors.textOnPrimary,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController password;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: AppStrings.registerNameLabel,
            hint: AppStrings.registerNameHint,
            controller: name,
            height: 44,
            labelGap: 8,
            trailing: Icon(
              Icons.person_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: AppStrings.registerEmailLabel,
            hint: AppStrings.registerEmailHint,
            controller: email,
            height: 44,
            labelGap: 8,
            keyboardType: TextInputType.emailAddress,
            trailing: Icon(
              Icons.mail_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: AppStrings.registerPhoneLabel,
            hint: AppStrings.registerPhoneHint,
            controller: phone,
            height: 44,
            labelGap: 8,
            keyboardType: TextInputType.phone,
            trailing: Icon(
              Icons.phone_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: AppStrings.registerPasswordLabel,
            hint: AppStrings.registerPasswordHint,
            controller: password,
            height: 44,
            labelGap: 8,
            obscureText: true,
            trailing: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

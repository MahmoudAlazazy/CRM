import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/di/app_scope.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_info_panel.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../../auth/presentation/login_screen.dart';
import '../domain/onboarding_draft.dart';
import '../domain/setup_options.dart';
import 'onboarding_labels.dart';
import 'verify_email_screen.dart';
import '../domain/signup_start.dart';
import '../domain/usecases/start_signup.dart';
import 'widgets/setup_summary_card.dart';

/// Setup step 7 of 7: review and create the company.
///
/// This is the only place setup reaches the server. The button creates the
/// company (owner, roles, pipeline, trial) and then sends the person to sign in;
/// while it runs the footer is disabled, and a failure keeps the person on this
/// step with the server's message — no account is left half-made, and the app
/// never opens the workspace from here.
class ReadyScreen extends StatefulWidget {
  const ReadyScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<ReadyScreen> createState() => _ReadyScreenState();
}

class _ReadyScreenState extends State<ReadyScreen> {
  bool _submitting = false;
  String? _error;

  OnboardingDraft get draft => widget.draft;
  SetupOptions get options => widget.options;

  String get _companyValue =>
      draft.companyName.isEmpty ? AppStrings.notSet : draft.companyName;

  String get _stagesValue => draft.stages.isEmpty
      ? AppStrings.notSet
      : AppStrings.readyStagesCount(ArabicDigits.of(draft.stages.length));

  String get _teamValue => draft.team.isEmpty
      ? AppStrings.readyNoTeam
      : AppStrings.readyTeamCount(ArabicDigits.of(draft.team.length));

  String get _planValue {
    if (draft.planCode == 'trial') {
      return 'تجربة مجانية ٣٠ يوم';
    }
    final String cycle = draft.billingCycle == 'yearly' ? 'سنوي' : 'شهري';
    final String name = draft.planName.isEmpty ? draft.planCode : draft.planName;
    return '$name · $cycle (طلب لمسؤول المنصة)';
  }

  List<SummaryEntry> get _entries {
    return <SummaryEntry>[
      SummaryEntry(
        icon: Icons.workspace_premium_outlined,
        label: AppStrings.readyPlan,
        value: _planValue,
      ),
      SummaryEntry(
        icon: Icons.apartment_rounded,
        label: AppStrings.readyCompany,
        value: _companyValue,
      ),
      SummaryEntry(
        icon: Icons.checklist_rounded,
        label: AppStrings.readyStages,
        value: _stagesValue,
      ),
      SummaryEntry(
        icon: Icons.chat_bubble_outline_rounded,
        label: AppStrings.readyWhatsapp,
        value: draft.whatsappLinked
            ? AppStrings.readyWhatsappLinked
            : AppStrings.readyWhatsappNotLinked,
      ),
      SummaryEntry(
        icon: Icons.people_alt_outlined,
        label: AppStrings.readyTeam,
        value: _teamValue,
      ),
      SummaryEntry(
        icon: Icons.flag_outlined,
        label: AppStrings.readyGoal,
        value: draft.goalAmount.isEmpty
            ? AppStrings.notSet
            : '${draft.goalAmount} ج.م',
      ),
      SummaryEntry(
        icon: Icons.alt_route_rounded,
        label: AppStrings.readyAssignment,
        value: OnboardingLabels.assignment(draft.assignmentMethod),
      ),
    ];
  }

  Future<void> _createAccount() async {
    if (_submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });

    final StartSignup? startSignup = AppScope.of(context).startSignup;
    if (startSignup == null) {
      await _openLogin();
      return;
    }

    try {
      final SignupStart started = await startSignup(draft);
      if (!mounted) return;
      setState(() => _submitting = false);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VerifyEmailScreen(
            draft: draft,
            verificationId: started.verificationId,
            sandbox: started.sandbox,
          ),
        ),
      );
      return;
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
      return;
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
      return;
    }

    await _openLogin();
  }

  Future<void> _openLogin() async {
    if (!mounted) return;
    setState(() => _submitting = false);
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 9,
        stepTitle: AppStrings.readyStepTitle,
        eyebrow: AppStrings.readyEyebrow,
        title: AppStrings.readyTitle,
        subtitle: AppStrings.readySubtitle,
        onBack: () => Navigator.of(context).maybePop(),
        badgeIcon: Icons.check_rounded,
        centered: true,
      ),
      footerLabel: AppStrings.readyAction,
      footerLoading: _submitting,
      onFooter: _createAccount,
      children: <Widget>[
        SetupSummaryCard(entries: _entries),
        if (_error != null) ...<Widget>[
          AppInfoPanel(
            icon: Icons.error_outline_rounded,
            title: _error!,
          ),
          Center(
            child: TextButton(
              onPressed: _submitting ? null : () => Navigator.of(context).maybePop(),
              child: Text(
                'رجوع',
                style: AppTypography.bodyStrong.copyWith(
                  fontSize: 12.5,
                  color: AppColors.sandText,
                ),
              ),
            ),
          ),
        ],
        const AppInfoPanel(
          icon: Icons.info_outline_rounded,
          title: AppStrings.readyNote,
        ),
      ],
    );
  }
}

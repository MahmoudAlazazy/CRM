import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_scope.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_info_panel.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../../home/presentation/home_screen.dart';
import '../domain/onboarding_draft.dart';
import '../domain/setup_options.dart';
import 'onboarding_labels.dart';
import 'widgets/setup_summary_card.dart';

/// Setup step 7 of 7: review and open the workspace.
class ReadyScreen extends StatelessWidget {
  const ReadyScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  String get _companyValue =>
      draft.companyName.isEmpty ? AppStrings.notSet : draft.companyName;

  String get _stagesValue => draft.stages.isEmpty
      ? AppStrings.notSet
      : AppStrings.readyStagesCount(ArabicDigits.of(draft.stages.length));

  String get _teamValue => draft.team.isEmpty
      ? AppStrings.readyNoTeam
      : AppStrings.readyTeamCount(ArabicDigits.of(draft.team.length));

  List<SummaryEntry> get _entries {
    return <SummaryEntry>[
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

  Future<void> _openWorkspace(BuildContext context) async {
    await AppScope.of(context).completeOnboarding(draft);
    if (!context.mounted) {
      return;
    }
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 7,
        stepTitle: AppStrings.readyStepTitle,
        eyebrow: AppStrings.readyEyebrow,
        title: AppStrings.readyTitle,
        subtitle: AppStrings.readySubtitle,
        onBack: () => Navigator.of(context).maybePop(),
        badgeIcon: Icons.check_rounded,
        centered: true,
      ),
      footerLabel: AppStrings.readyAction,
      onFooter: () => _openWorkspace(context),
      children: <Widget>[
        SetupSummaryCard(entries: _entries),
        const AppInfoPanel(
          icon: Icons.info_outline_rounded,
          title: AppStrings.readyNote,
        ),
      ],
    );
  }
}

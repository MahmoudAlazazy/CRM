import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_info_panel.dart';
import '../../../../core/widgets/app_option_sheet.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_enums.dart';
import '../domain/setup_options.dart';
import '../domain/team_member.dart';
import 'goals_screen.dart';
import 'onboarding_labels.dart';
import 'widgets/team_member_form.dart';
import 'widgets/team_seats_card.dart';

/// Setup step 5 of 7: the sales team.
class TeamScreen extends StatefulWidget {
  const TeamScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _teamName = TextEditingController();

  late List<TeamMember> _members = widget.draft.team;
  TeamRole? _role;

  @override
  void dispose() {
    _email.dispose();
    _teamName.dispose();
    super.dispose();
  }

  Future<void> _pickRole() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.teamRoleSheet,
      selectedValue: _role?.name,
      options: TeamRole.values
          .map(
            (TeamRole role) =>
                AppOption(value: role.name, label: OnboardingLabels.role(role)),
          )
          .toList(),
    );
    if (value != null) {
      setState(() {
        _role = TeamRole.values.firstWhere(
          (TeamRole item) => item.name == value,
        );
      });
    }
  }

  void _addMember() {
    final String email = _email.text.trim();
    final TeamRole? role = _role;
    if (email.isEmpty || role == null) {
      return;
    }
    setState(() {
      _members = <TeamMember>[
        ..._members,
        TeamMember(email: email, role: role, teamName: _teamName.text.trim()),
      ];
      _email.clear();
      _teamName.clear();
      _role = null;
    });
  }

  void _continue() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalsScreen(
          draft: widget.draft.copyWith(team: _members),
          options: widget.options,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 4,
        stepTitle: AppStrings.teamStepTitle,
        eyebrow: AppStrings.teamEyebrow,
        title: AppStrings.teamTitle,
        subtitle: AppStrings.teamSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.continueAction,
      onFooter: _continue,
      children: <Widget>[
        TeamSeatsCard(used: _members.length),
        TeamMemberForm(
          emailController: _email,
          teamController: _teamName,
          roleLabel: _role == null ? '' : OnboardingLabels.role(_role!),
          onPickRole: _pickRole,
          onAdd: _addMember,
          showEmptyNote: _members.isEmpty,
        ),
        const AppInfoPanel(
          icon: Icons.lock_outline_rounded,
          title: AppStrings.teamPrivacyTitle,
          body: AppStrings.teamPrivacyBody,
        ),
      ],
    );
  }
}

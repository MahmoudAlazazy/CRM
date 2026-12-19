import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../domain/team_summary.dart';

/// Guide screen: الفرق — who is grouped with whom, and who leads them.
///
/// A team is a grouping only: removing someone from a team never touches their
/// place in the company, and the server says the same.
class SettingsTeamsScreen extends StatefulWidget {
  const SettingsTeamsScreen({super.key});

  @override
  State<SettingsTeamsScreen> createState() => _SettingsTeamsScreenState();
}

class _SettingsTeamsScreenState extends State<SettingsTeamsScreen> {
  Future<List<TeamSummary>>? _teams;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _teams ??= _load();
  }

  Future<List<TeamSummary>> _load() =>
      AppScope.of(context).loadTeams?.call() ??
      Future<List<TeamSummary>>.value(const <TeamSummary>[]);

  Future<void> _reload() async {
    setState(() => _teams = _load());
    await _teams;
  }

  Future<void> _createTeam() async {
    final Future<void> Function(String name, String? managerMembershipId)?
        createTeam = AppScope.of(context).createTeam;
    if (createTeam == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsNewTeam,
      labels: <String>['اسم الفريق'],
      hints: <String>['مثال: فريق أ'],
      confirmLabel: 'أنشئ',
    );
    if (values == null || (values['اسم الفريق'] ?? '').trim().isEmpty) {
      return;
    }
    try {
      await createTeam(values['اسم الفريق']!.trim(), null);
      if (!mounted) return;
      await _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsTeamSaveFailed)),
      );
    }
  }

  Future<void> _openTeam(TeamSummary team) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      barrierColor: AppColors.primary.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (BuildContext sheetContext) => _TeamSheet(
        team: team,
        onAddMember: () => _addMember(sheetContext, team),
        onRemoveMember: (String membershipId) =>
            _removeMember(sheetContext, team, membershipId),
        onDelete: () => _deleteTeam(sheetContext, team),
      ),
    );
  }

  Future<void> _addMember(BuildContext sheetContext, TeamSummary team) async {
    final Future<List<TeamCandidate>> Function()? loadCandidates =
        AppScope.of(sheetContext).loadTeamCandidates;
    final Future<void> Function(String, String)? addMember =
        AppScope.of(sheetContext).addTeamMember;
    if (loadCandidates == null || addMember == null) {
      return;
    }
    final List<TeamCandidate> people = await loadCandidates();
    final List<TeamCandidate> free = people
        .where(
          (TeamCandidate person) => !team.members.any(
            (TeamMember member) => member.membershipId == person.membershipId,
          ),
        )
        .toList();
    if (!sheetContext.mounted) return;
    if (free.isEmpty) {
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsTeamNoOneLeft)),
      );
      return;
    }
    final String? picked = await showAppOptionSheet(
      sheetContext,
      title: AppStrings.settingsTeamAddMember,
      options: <AppOption>[
        for (final TeamCandidate person in free)
          AppOption(value: person.membershipId, label: person.name),
      ],
    );
    if (picked == null || !sheetContext.mounted) {
      return;
    }
    try {
      await addMember(team.id, picked);
      if (!sheetContext.mounted) return;
      Navigator.of(sheetContext).pop();
      await _reload();
    } catch (_) {
      if (!sheetContext.mounted) return;
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsTeamSaveFailed)),
      );
    }
  }

  Future<void> _removeMember(
    BuildContext sheetContext,
    TeamSummary team,
    String membershipId,
  ) async {
    final Future<void> Function(String, String)? removeMember =
        AppScope.of(sheetContext).removeTeamMember;
    if (removeMember == null) {
      return;
    }
    try {
      await removeMember(team.id, membershipId);
      if (!sheetContext.mounted) return;
      Navigator.of(sheetContext).pop();
      await _reload();
    } catch (_) {
      if (!sheetContext.mounted) return;
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsTeamSaveFailed)),
      );
    }
  }

  Future<void> _deleteTeam(BuildContext sheetContext, TeamSummary team) async {
    final Future<void> Function(String)? deleteTeam =
        AppScope.of(sheetContext).deleteTeam;
    if (deleteTeam == null) {
      return;
    }
    try {
      await deleteTeam(team.id);
      if (!sheetContext.mounted) return;
      Navigator.of(sheetContext).pop();
      await _reload();
    } catch (_) {
      if (!sheetContext.mounted) return;
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsTeamSaveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsTeams,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.settingsBarTitle,
              eyebrow: AppStrings.settingsEyebrow,
              headline: AppStrings.settingsTeamsTitle,
              description: AppStrings.settingsTeamsBody,
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: FutureBuilder<List<TeamSummary>>(
                  future: _teams,
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<List<TeamSummary>> snapshot,
                  ) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError) {
                      return Column(
                        children: <Widget>[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(
                              child: Text(AppStrings.settingsTeamsFailed),
                            ),
                          ),
                          AppPrimaryButton(
                            label: AppStrings.billingRetry,
                            onPressed: _reload,
                          ),
                        ],
                      );
                    }
                    final List<TeamSummary> teams =
                        snapshot.data ?? const <TeamSummary>[];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (teams.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(
                              child: Text(AppStrings.settingsTeamsEmpty),
                            ),
                          )
                        else
                          for (final TeamSummary team in teams)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: AppCard(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  12,
                                  14,
                                  12,
                                ),
                                child: InkWell(
                                  onTap: () => _openTeam(team),
                                  child: Row(
                                    children: <Widget>[
                                      Container(
                                        height: 34,
                                        width: 34,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.mintTint,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.groups_2_outlined,
                                          size: 18,
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              team.name,
                                              style: AppTypography.bodyStrong
                                                  .copyWith(fontSize: 13.5),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              team.managerName.isEmpty
                                                  ? AppStrings
                                                      .settingsTeamNoManager
                                                  : team.managerName,
                                              style: AppTypography.caption
                                                  .copyWith(fontSize: 10.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        AppStrings.settingsTeamMembers(
                                          team.memberCount,
                                        ),
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 10.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.chevron_left_rounded,
                                        size: 20,
                                        color: AppColors.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        const SizedBox(height: AppSpacing.xs),
                        AppPrimaryButton(
                          label: AppStrings.settingsNewTeam,
                          icon: Icons.add_rounded,
                          onPressed: _createTeam,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamSheet extends StatelessWidget {
  const _TeamSheet({
    required this.team,
    required this.onAddMember,
    required this.onRemoveMember,
    required this.onDelete,
  });

  final TeamSummary team;
  final VoidCallback onAddMember;
  final ValueChanged<String> onRemoveMember;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(team.name, style: AppTypography.cardTitle),
            const SizedBox(height: 2),
            Text(
              team.managerName.isEmpty
                  ? AppStrings.settingsTeamNoManager
                  : team.managerName,
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (team.members.isEmpty)
              const Text(AppStrings.settingsTeamNoMembers)
            else
              for (final TeamMember member in team.members)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              member.name,
                              style: AppTypography.bodyStrong.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            if (member.roleName.isNotEmpty)
                              Text(
                                member.roleName,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (member.isManager)
                        Text(
                          AppStrings.settingsTeamManagerBadge,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            color: AppColors.accent,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: () => onRemoveMember(member.membershipId),
                          child: const Text(AppStrings.settingsTeamRemove),
                        ),
                    ],
                  ),
                ),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              label: AppStrings.settingsTeamAddMember,
              icon: Icons.person_add_alt_1_outlined,
              onPressed: onAddMember,
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: onDelete,
              child: const Text(AppStrings.settingsTeamDelete),
            ),
          ],
        ),
      ),
    );
  }
}

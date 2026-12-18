import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../projects/presentation/unit_match_screen.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../domain/lead.dart';
import '../domain/lead_profile.dart';
import 'widgets/call_result_sheet.dart';
import 'widgets/contact_log_card.dart';
import 'widgets/lead_actions_row.dart';
import 'widgets/lead_interest_card.dart';
import 'widgets/lead_profile_hero.dart';
import 'widgets/matching_units_card.dart';

/// Screen 4: a single lead profile.
class LeadDetailScreen extends StatefulWidget {
  const LeadDetailScreen({required this.lead, super.key});

  final Lead lead;

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  Future<LeadProfile>? _profile;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profile ??= AppScope.of(context).getLeadProfile(widget.lead.id);
  }

  Future<void> _addTask(BuildContext context, String leadName) async {
    final Future<void> Function(String)? addTask =
        AppScope.of(context).addTask;
    if (addTask == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: 'مهمة جديدة',
      labels: <String>['المهمة'],
      hints: <String>['متابعة $leadName'],
      confirmLabel: 'إضافة',
    );
    if (values == null || (values['المهمة'] ?? '').isEmpty) {
      return;
    }
    try {
      await addTask(values['المهمة']!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتضافت المهمة.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف المهمة دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.leadProfile,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: FutureBuilder<LeadProfile>(
          future: _profile,
          builder: (BuildContext context, AsyncSnapshot<LeadProfile> snapshot) {
            final LeadProfile? profile = snapshot.data;
            if (profile == null) {
              return Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              );
            }

            return Column(
              children: <Widget>[
                AppTopBar(
                  title: AppStrings.leadProfileTitle,
                  leadingIcon: Icons.chevron_left_rounded,
                  onLeading: () => Navigator.of(context).maybePop(),
                  trailingIcon: Icons.notifications_none_rounded,
                  onTrailing: () {},
                  roundedBottom: false,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        LeadProfileHero(profile: profile),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            15,
                            AppSpacing.page,
                            AppSpacing.lg,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              LeadActionsRow(
                                onCall: () => showCallResultSheet(
                                  context,
                                  leadName: profile.lead.name,
                                ),
                                onWhatsapp: () {},
                                onTask: () => _addTask(context, profile.lead.name),
                              ),
                              const SizedBox(height: 10),
                              LeadInterestCard(facts: profile.facts),
                              const SizedBox(height: 10),
                              MatchingUnitsCard(
                                summary: profile.matchingUnitsSummary,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const UnitMatchScreen(),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              ContactLogCard(entries: profile.contactLog),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppBottomNavBar(
                  tabs: navTabsFor(AppScope.sessionOf(context).session),
                  active: AppNavTab.leads,
                  onSelect: (AppNavTab tab) {
                    if (tab == AppNavTab.home) {
                      Navigator.of(context)
                          .popUntil((Route<dynamic> route) => route.isFirst);
                    }
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../domain/lead.dart';
import 'lead_detail_screen.dart';
import 'pipeline_screen.dart';
import 'widgets/lead_card.dart';
import 'widgets/leads_filters.dart';
import 'widgets/leads_hero.dart';
import 'widgets/leads_results.dart';
import 'widgets/leads_search_field.dart';

/// Screen 3: the sales list.
class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  Future<List<Lead>>? _leads;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _leads ??= AppScope.of(context).getLeads();
  }

  void _openLead(Lead lead) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LeadDetailScreen(lead: lead)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppTopBar(
            title: AppStrings.leadsTitle,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            trailingIcon: Icons.view_kanban_outlined,
            onTrailing: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PipelineScreen()),
            ),
            roundedBottom: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const LeadsHero(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const LeadsSearchField(),
                        const SizedBox(height: AppSpacing.xs),
                        const LeadsFilters(),
                        const SizedBox(height: 4),
                        FutureBuilder<List<Lead>>(
                          future: _leads,
                          builder:
                              (
                                BuildContext context,
                                AsyncSnapshot<List<Lead>> snapshot,
                              ) {
                                final List<Lead>? leads = snapshot.data;
                                if (leads == null) {
                                  return const Padding(
                                    padding: EdgeInsets.only(
                                      top: AppSpacing.xxl,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  );
                                }
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    LeadsResults(
                                      resultsLabel: AppStrings.resultsCount(
                                        ArabicDigits.of(leads.length),
                                      ),
                                    ),
                                    for (final Lead lead in leads)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xs,
                                        ),
                                        child: LeadCard(
                                          lead: lead,
                                          onTap: () => _openLead(lead),
                                        ),
                                      ),
                                  ],
                                );
                              },
                        ),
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
                Navigator.of(context).maybePop();
              }
            },
          ),
        ],
      ),
    );
  }
}

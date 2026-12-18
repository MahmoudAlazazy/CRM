import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/open_screen.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../account/presentation/account_screen.dart';
import '../../auth/domain/session.dart';
import '../../conversations/presentation/conversations_screen.dart';
import '../../leads/presentation/leads_screen.dart';
import '../domain/home_greeting.dart';
import '../domain/home_overview.dart';
import 'widgets/activity_list_card.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_stats_row.dart';
import 'widgets/monthly_goal_card.dart';

/// Screen 2: today's overview.
class HomeScreen extends StatefulWidget {
  const HomeScreen({this.now, super.key});

  /// Fixed clock for tests and screenshots; the app passes nothing and the
  /// header reads the real device time.
  final DateTime? now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<HomeOverview>? _overview;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _overview ??= AppScope.of(context).getHomeOverview();
  }

  void _openLeads() {
    openScreen(context, AppScreen.leads, (_) => const LeadsScreen());
  }

  void _openConversations() {
    openScreen(
      context,
      AppScreen.conversations,
      (_) => const ConversationsScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<HomeOverview>(
        future: _overview,
        builder: (BuildContext context, AsyncSnapshot<HomeOverview> snapshot) {
          final HomeOverview? overview = snapshot.data;
          if (overview == null) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            );
          }

          // The name and the clock are the device's, not the demo data's: the
          // header must greet the person who actually signed in, at their hour.
          final Session? session = AppScope.sessionOf(context).session;
          final DateTime now = widget.now ?? DateTime.now();
          final HomeOverview live = overview.copyWith(
            greeting: greetingFor(now, session?.account?.name),
            dateLabel: dateLabelFor(now),
          );

          return Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      HomeHero(overview: live, onOpenAgenda: _openLeads),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          6,
                          AppSpacing.page,
                          AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            HomeStatsRow(stats: live.stats),
                            const SizedBox(height: 30),
                            MonthlyGoalCard(goal: live.goal),
                            const SizedBox(height: 25),
                            const _ActivitySectionHeader(),
                            const SizedBox(height: 10),
                            ActivityListCard(
                              activities: live.activities,
                              onTap: (_) => _openLeads(),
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
                active: AppNavTab.home,
                onSelect: (AppNavTab tab) =>
                    openNavTab(context, tab, current: AppNavTab.home),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivitySectionHeader extends StatelessWidget {
  const _ActivitySectionHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(AppStrings.lastActivityTitle, style: AppTypography.sectionTitle),
        const Spacer(),
        Text(
          AppStrings.notificationsLink,
          style: AppTypography.bodyStrong.copyWith(
            fontSize: 12,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 2),
        Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.secondary),
      ],
    );
  }
}

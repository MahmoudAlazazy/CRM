import 'package:material_ui/material_ui.dart';
import '../../notifications/presentation/notifications_screen.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../domain/today_task.dart';
import '../domain/today_work.dart';
import 'today_filter_bar.dart';
import 'widgets/today_manager_card.dart';
import 'widgets/today_month_card.dart';
import 'widgets/today_stats_row.dart';
import 'widgets/today_task_card.dart';

/// Guide screen: شغل النهارده — the sales agent's own plan for today.
class TodayWorkScreen extends StatefulWidget {
  const TodayWorkScreen({super.key});

  @override
  State<TodayWorkScreen> createState() => _TodayWorkScreenState();
}

class _TodayWorkScreenState extends State<TodayWorkScreen> {
  Future<TodayWork>? _work;
  List<TodayTask>? _tasks;
  TodayTaskFilter _filter = TodayTaskFilter.all;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _work ??= AppScope.of(context).getTodayWork();
  }

  void _toggle(TodayTask task) {
    setState(() {
      _tasks = _tasks!
          .map(
            (TodayTask item) =>
                item.id == task.id ? item.copyWith(isDone: !item.isDone) : item,
          )
          .toList();
    });
  }

  void _openTask(TodayTask task) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          task.kind == TodayTaskKind.viewing
              ? AppStrings.todayFilterViewings
              : AppStrings.todayTaskReply,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.todayWork,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
            onSelect: (AppNavTab tab) => openNavTab(context, tab),
          tabs: navTabsFor(AppScope.sessionOf(context).session),
          active: null,
        ),
        body: FutureBuilder<TodayWork>(
          future: _work,
          builder: (BuildContext context, AsyncSnapshot<TodayWork> snap) {
            final TodayWork? work = snap.data;
            final List<TodayTask>? tasks = work == null
                ? null
                : (_tasks ??= work.tasks);

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppPageHero(
                    eyebrow: AppStrings.todayEyebrow,
                    title: AppStrings.todayTitle,
                    subtitle: AppStrings.todaySubtitle,
                    actions: <Widget>[
                      AppRoundIconButton(
                        icon: Icons.chevron_left_rounded,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      AppRoundIconButton(
                        icon: Icons.notifications_none_rounded,
                        onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      ),
                      ),
                    ],
                  ),
                  if (work == null || tasks == null)
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xxl),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondary,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        AppSpacing.md,
                        AppSpacing.page,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TodayStatsRow(stats: TodayStats.from(tasks)),
                          const SizedBox(height: AppSpacing.md),
                          TodayFilterBar(
                            selected: _filter,
                            onSelect: (TodayTaskFilter filter) =>
                                setState(() => _filter = filter),
                          ),
                          const SizedBox(height: 10),
                          ..._taskList(tasks),
                          const SizedBox(height: AppSpacing.md),
                          TodayMonthCard(work: work),
                          const SizedBox(height: AppSpacing.sm),
                          TodayManagerCard(
                            message: work.managerMessage,
                            sender: work.managerName,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _taskList(List<TodayTask> tasks) {
    final List<TodayTask> visible = tasks
        .where((TodayTask task) => _filter.matches(task))
        .toList();

    if (visible.isEmpty) {
      return <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(
            AppStrings.todayEmpty,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ];
    }

    return <Widget>[
      for (int i = 0; i < visible.length; i++) ...<Widget>[
        if (i > 0) const SizedBox(height: 10),
        TodayTaskCard(
          task: visible[i],
          onToggle: () => _toggle(visible[i]),
          onOpen: () => _openTask(visible[i]),
        ),
      ],
    ];
  }
}

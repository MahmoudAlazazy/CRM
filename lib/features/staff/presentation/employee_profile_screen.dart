import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../domain/employee_profile.dart';
import 'widgets/attendance_log_card.dart';
import 'widgets/employee_activity_card.dart';
import 'widgets/employee_stats_grid.dart';
import 'widgets/employee_summary_card.dart';
import 'widgets/work_time_card.dart';

/// Guide screen: بروفايل الموظف — what the manager sees for one employee.
class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  Future<EmployeeProfile>? _profile;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profile ??= AppScope.of(context).getEmployeeProfile();
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.employeeProfile,
      child: Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AppBottomNavBar(
                tabs: navTabsFor(AppScope.sessionOf(context).session),
                active: null),
      body: FutureBuilder<EmployeeProfile>(
        future: _profile,
        builder: (BuildContext context, AsyncSnapshot<EmployeeProfile> snap) {
          final EmployeeProfile? profile = snap.data;

          return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppPageHero(
                        eyebrow: AppStrings.staffEyebrow,
                        title: AppStrings.staffProfileTitle,
                        subtitle: AppStrings.staffSubtitle,
                        actions: <Widget>[
                          AppRoundIconButton(
                            icon: Icons.chevron_left_rounded,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ],
                      ),
                      if (profile == null)
                        const Padding(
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
                              EmployeeSummaryCard(profile: profile),
                              const SizedBox(height: AppSpacing.sm),
                              EmployeeStatsGrid(profile: profile),
                              const SizedBox(height: AppSpacing.md),
                              WorkTimeCard(profile: profile),
                              const SizedBox(height: AppSpacing.sm),
                              AttendanceLogCard(entries: profile.attendance),
                              const SizedBox(height: AppSpacing.md),
                              const Text(
                                AppStrings.staffActivity,
                                style: AppTypography.sectionTitle,
                              ),
                              const SizedBox(height: 10),
                              EmployeeActivityCard(actions: profile.actions),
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
}

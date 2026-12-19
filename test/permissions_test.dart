import 'package:flutter_test/flutter_test.dart';
import 'package:sakna_crm/core/navigation/app_screen.dart';
import 'package:sakna_crm/core/navigation/nav_tabs.dart';
import 'package:sakna_crm/core/widgets/app_bottom_nav_bar.dart';
import 'package:sakna_crm/features/auth/domain/app_permission.dart';
import 'package:sakna_crm/features/auth/domain/app_role.dart';
import 'package:sakna_crm/features/auth/domain/session.dart';

void main() {
  group('role bundles', () {
    test('assistant runs the daily work only', () {
      const AppRole role = AppRole.assistant;
      expect(role.can(AppPermission.todayView), isTrue);
      expect(role.can(AppPermission.conversationsReply), isTrue);
      expect(role.can(AppPermission.conversationsChangeStage), isFalse);
      expect(role.can(AppPermission.dashboardView), isFalse);
      expect(role.can(AppPermission.companySettingsManage), isFalse);
      expect(role.can(AppPermission.systemConsoleView), isFalse);
      expect(role.permissions.length, 7);
    });

    test('sales adds stage changes and agenda editing', () {
      const AppRole role = AppRole.sales;
      expect(role.can(AppPermission.conversationsChangeStage), isTrue);
      expect(role.can(AppPermission.agendaManage), isTrue);
      expect(role.can(AppPermission.conversationsAssign), isFalse);
      expect(role.permissions.length, 9);
    });

    test('team manager adds the management bundle', () {
      const AppRole role = AppRole.teamManager;
      expect(role.can(AppPermission.dashboardView), isTrue);
      expect(role.can(AppPermission.staffProfileView), isTrue);
      expect(role.can(AppPermission.reportsView), isTrue);
      expect(role.can(AppPermission.leadsImport), isTrue);
      expect(role.can(AppPermission.onboardingRun), isFalse);
      expect(role.permissions.length, 17);
    });

    test('company owner adds the setup flow', () {
      const AppRole role = AppRole.companyOwner;
      expect(role.can(AppPermission.onboardingRun), isTrue);
      expect(role.can(AppPermission.billingView), isTrue);
      expect(role.can(AppPermission.teamRolesManage), isTrue);
      expect(role.permissions.length, 20);
    });

    test('team manager runs the company settings, not the plan or the roles', () {
      const AppRole role = AppRole.teamManager;
      expect(role.can(AppPermission.companySettingsManage), isTrue);
      expect(role.can(AppPermission.billingView), isFalse);
      expect(role.can(AppPermission.teamRolesManage), isFalse);
    });

    test('system owner sees the console and no company data', () {
      const AppRole role = AppRole.systemOwner;
      expect(role.can(AppPermission.systemConsoleView), isTrue);
      expect(role.can(AppPermission.dashboardView), isFalse);
      expect(role.can(AppPermission.leadsView), isFalse);
      expect(role.permissions.length, 1);
    });
  });

  group('screen table', () {
    test('login and account are open, setup needs onboarding', () {
      expect(AppScreen.login.permission, isNull);
      expect(AppScreen.account.permission, isNull);
      expect(AppScreen.company.permission, AppPermission.onboardingRun);
      expect(AppScreen.ready.permission, AppPermission.onboardingRun);
    });

    test('each screen maps to its permission', () {
      expect(AppScreen.home.permission, AppPermission.dashboardView);
      expect(AppScreen.todayWork.permission, AppPermission.todayView);
      expect(AppScreen.chat.permission, AppPermission.conversationsView);
      expect(
        AppScreen.changeStage.permission,
        AppPermission.conversationsChangeStage,
      );
      expect(AppScreen.assign.permission, AppPermission.conversationsAssign);
      expect(AppScreen.leadProfile.permission, AppPermission.leadsView);
      expect(AppScreen.callResult.permission, AppPermission.leadsEdit);
      expect(AppScreen.pipeline.permission, AppPermission.pipelineView);
      expect(
        AppScreen.employeeProfile.permission,
        AppPermission.staffProfileView,
      );
    });

    test('settings split by who owns them', () {
      expect(
        AppScreen.settingsCompany.permission,
        AppPermission.companySettingsManage,
      );
      expect(
        AppScreen.settingsStages.permission,
        AppPermission.companySettingsManage,
      );
      expect(AppScreen.settingsBilling.permission, AppPermission.billingView);
      expect(
        AppScreen.settingsRoles.permission,
        AppPermission.teamRolesManage,
      );
    });

    test('every screen except login and account needs a permission', () {
      for (final AppScreen screen in AppScreen.values) {
        if (screen == AppScreen.login || screen == AppScreen.account) {
          continue;
        }
        expect(screen.permission, isNotNull, reason: screen.name);
      }
    });
  });

  group('bottom tabs follow permissions', () {
    test('assistant gets no dashboard tab', () {
      const Session session = Session(role: AppRole.assistant);
      expect(navTabsFor(session), <AppNavTab>[
        AppNavTab.conversations,
        AppNavTab.leads,
        AppNavTab.agenda,
        AppNavTab.profile,
      ]);
    });

    test('team manager gets every tab', () {
      const Session session = Session(role: AppRole.teamManager);
      expect(navTabsFor(session), <AppNavTab>[
        AppNavTab.home,
        AppNavTab.conversations,
        AppNavTab.leads,
        AppNavTab.agenda,
        AppNavTab.profile,
      ]);
    });

    test('system owner keeps only the profile tab', () {
      const Session session = Session(role: AppRole.systemOwner);
      expect(navTabsFor(session), <AppNavTab>[AppNavTab.profile]);
    });
  });
}

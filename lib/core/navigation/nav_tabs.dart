import '../../features/auth/domain/app_permission.dart';
import '../../features/auth/domain/session.dart';
import '../widgets/app_bottom_nav_bar.dart';

/// The bottom tabs a session may use, derived from its permissions only.
List<AppNavTab> navTabsFor(Session session) {
  return <AppNavTab>[
    if (session.can(AppPermission.dashboardView)) AppNavTab.home,
    if (session.can(AppPermission.conversationsView)) AppNavTab.conversations,
    if (session.can(AppPermission.leadsView)) AppNavTab.leads,
    if (session.can(AppPermission.agendaView)) AppNavTab.agenda,
    if (session.can(AppPermission.reportsView)) AppNavTab.reports,
    AppNavTab.profile,
  ];
}

import 'package:material_ui/material_ui.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/agenda/presentation/agenda_screen.dart';
import '../../features/conversations/presentation/conversations_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/leads/presentation/leads_screen.dart';
import '../widgets/app_bottom_nav_bar.dart';

/// Moves to the screen behind a bottom-bar tab.
///
/// The tab bar is on every main screen, so its handler lives here once instead
/// of being rebuilt, or forgotten, on each of them. Selecting the tab you are
/// already on does nothing.
void openNavTab(BuildContext context, AppNavTab tab, {AppNavTab? current}) {
  if (tab == current) {
    return;
  }
  final Widget screen = switch (tab) {
    AppNavTab.home => const HomeScreen(),
    AppNavTab.conversations => const ConversationsScreen(),
    AppNavTab.leads => const LeadsScreen(),
    AppNavTab.agenda => const AgendaScreen(),
    AppNavTab.profile => const AccountScreen(),
  };
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(builder: (_) => screen),
  );
}

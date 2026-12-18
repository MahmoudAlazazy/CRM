import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/conversation.dart';
import 'chat_screen.dart';
import 'widgets/conversation_filters.dart';
import 'widgets/conversation_tile.dart';

/// Inbox: every customer thread in one list.
class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  Future<List<Conversation>>? _conversations;
  ConversationFilter _filter = ConversationFilter.all;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _conversations ??= AppScope.of(context).getConversations();
  }

  void _openChat(Conversation conversation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(conversation: conversation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          const AppPageHeader(
            barTitle: AppStrings.conversationsBarTitle,
            eyebrow: AppStrings.conversationsEyebrow,
            headline: AppStrings.conversationsTitle,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xs,
              AppSpacing.page,
              AppSpacing.xs,
            ),
            child: ConversationFilters(
              selected: _filter,
              onSelect: (ConversationFilter filter) =>
                  setState(() => _filter = filter),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Conversation>>(
              future: _conversations,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<Conversation>> snapshot,
                  ) {
                    final List<Conversation>? all = snapshot.data;
                    if (all == null) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondary,
                        ),
                      );
                    }
                    final List<Conversation> visible = all
                        .where((Conversation item) => item.matches(_filter))
                        .toList();
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        AppSpacing.lg,
                      ),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (BuildContext context, int index) =>
                          ConversationTile(
                            conversation: visible[index],
                            onTap: () => _openChat(visible[index]),
                          ),
                    );
                  },
            ),
          ),
          AppBottomNavBar(
            onSelect: (AppNavTab tab) => openNavTab(context, tab),
            tabs: navTabsFor(AppScope.sessionOf(context).session),
            active: AppNavTab.conversations,
          ),
        ],
      ),
    );
  }
}

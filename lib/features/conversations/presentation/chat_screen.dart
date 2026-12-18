import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../auth/domain/app_permission.dart';
import '../../auth/presentation/not_allowed_screen.dart';
import '../../auth/presentation/session_controller.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_page_header.dart';
import '../data/api_conversation_repository.dart';
import '../domain/conversation.dart';
import 'widgets/chat_action_bar.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_entry_bubble.dart';

/// One customer thread with its conversation actions.
class ChatScreen extends StatefulWidget {
  const ChatScreen({required this.conversation, super.key});

  final Conversation conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const List<String> _stages = <String>[
    'جديد',
    'تم التواصل',
    'مؤهل',
    'معاينة',
    'تفاوض',
    'حجز',
    'تعاقد',
  ];

  static const List<String> _snoozeOptions = <String>[
    'نص ساعة',
    'ساعة',
    '3 ساعات',
    'آخر النهار',
    'بكرة الصبح',
    'الأسبوع ده',
    'ميعاد مخصص',
  ];

  static const List<String> _closeReasons = <String>[
    'اتباع أو اتحجز',
    'مش مهتم',
    'السعر',
    'راح لمنافس',
    'رقم غلط',
  ];

  static const List<AppOption> _canned = <AppOption>[
    AppOption(value: 'الأسعار', label: 'الأسعار والمقدم'),
    AppOption(value: 'حجز معاينة', label: 'حجز معاينة'),
    AppOption(value: 'اللوكيشن', label: 'اللوكيشن والموقع'),
  ];

  final TextEditingController _controller = TextEditingController();
  final List<ChatEntry> _added = <ChatEntry>[];

  Future<ConversationThread>? _thread;
  late String _stage = widget.conversation.stage;
  late String _owner = widget.conversation.ownerName;
  String? _snoozeLabel;
  bool _isClosed = false;
  bool _isNote = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _thread ??= AppScope.of(context)
        .getConversationThread(widget.conversation.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addEntry(ChatEntryKind kind, String text) {
    setState(() {
      _added.add(ChatEntry(kind: kind, text: text, timeLabel: 'الآن'));
    });
  }

  /// Opens the not-allowed page for an action this role may not take.
  void _blocked(AppScreen screen) {
    final SessionController session = AppScope.sessionOf(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotAllowedScreen(
          session: session,
          screen: screen,
          onBack: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }

  Future<void> _changeStage() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.changeStageTitle,
      options: _stages
          .map((String stage) => AppOption(value: stage, label: stage))
          .toList(),
      confirmLabel: AppStrings.saveAction,
      selectedValue: _stage,
    );
    if (value == null || value == _stage) {
      return;
    }
    setState(() => _stage = value);
    _addEntry(ChatEntryKind.event, 'اتغيرت المرحلة لـ $value · $_owner');
  }

  Future<void> _assign({required bool isAssistant}) async {
    final String? value = await showAppOptionSheet(
      context,
      title: isAssistant ? AppStrings.assistantTitle : AppStrings.assignTitle,
      subtitle: isAssistant
          ? AppStrings.selectAssistant
          : AppStrings.selectEmployee,
      options: const <AppOption>[
        AppOption(
          value: 'عمر حسن',
          label: 'عمر حسن',
          subtitle: '3 محادثات · متاح',
        ),
        AppOption(
          value: 'سلمى ناصر',
          label: 'سلمى ناصر',
          subtitle: '5 محادثات · مشغول',
        ),
        AppOption(
          value: 'حازم فؤاد',
          label: 'حازم فؤاد',
          subtitle: '1 محادثة · متاح',
        ),
      ],
      selectedValue: isAssistant ? null : _owner,
      confirmLabel: AppStrings.saveAction,
    );
    if (value == null) {
      return;
    }
    if (isAssistant) {
      _addEntry(ChatEntryKind.event, 'اتضاف $value كمساعد على المحادثة');
      return;
    }
    setState(() => _owner = value);
    _addEntry(ChatEntryKind.event, 'اتعيّنت المحادثة لـ $value');
  }

  Future<void> _snooze() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.snoozeTitle,
      options: _snoozeOptions
          .map((String option) => AppOption(value: option, label: option))
          .toList(),
    );
    if (value == null) {
      return;
    }
    setState(() => _snoozeLabel = 'هترجع $value');
  }

  Future<void> _close() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.closeTitle,
      subtitle: AppStrings.closeSubtitle,
      options: _closeReasons
          .map((String reason) => AppOption(value: reason, label: reason))
          .toList(),
      confirmLabel: AppStrings.closeAction,
    );
    if (value == null) {
      return;
    }
    setState(() => _isClosed = true);
    _addEntry(ChatEntryKind.event, 'اتقفلت المحادثة · السبب: $value');
  }

  Future<void> _pickCanned() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.cannedReplies,
      options: _canned,
    );
    if (value != null) {
      _controller.text = 'رد جاهز: $value';
    }
  }

  Future<void> _send() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    _controller.clear();
    if (_isNote) {
      _addEntry(ChatEntryKind.internalNote, text);
      return;
    }
    // A real conversation sends to the server; the entry only appears once the
    // server accepted it.
    final ApiConversationRepository? api = AppScope.of(context).conversations;
    if (api != null && widget.conversation.id.isNotEmpty) {
      try {
        final ChatEntry saved = await api.reply(widget.conversation.id, text);
        if (!mounted) return;
        _addEntry(saved.kind, saved.text);
        return;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرسالة ما اتبعتتش. جرّب تاني.')),
        );
        return;
      }
    }
    _addEntry(ChatEntryKind.outgoing, text);
  }

  void _suggestReply() {
    _controller.text =
        'تمام يا ${widget.conversation.leadName.split(' ').first}، عندي وحدتين قريبين من طلبك. تحب أبعتلك التفاصيل؟';
  }

  void _summarize() {
    _addEntry(
      ChatEntryKind.aiSummary,
      'العميل بيسأل عن وحدة في حدود ميزانيته، ومحتاج رد بالوحدات المتاحة.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);

    return PermissionGate(
      screen: AppScreen.chat,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.conversationsBarTitle,
            eyebrow: AppStrings.conversationsEyebrow,
            headline: widget.conversation.leadName,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            trailingIcon: Icons.phone_in_talk_outlined,
            onTrailing: () {},
            ),
            ChatActionBar(
              stageLabel: _stage,
              onStage: session.can(AppPermission.conversationsChangeStage)
                  ? _changeStage
                  : () => _blocked(AppScreen.changeStage),
              onAssign: session.can(AppPermission.conversationsAssign)
                  ? () => _assign(isAssistant: false)
                  : () => _blocked(AppScreen.assign),
              onAssistant: () => _assign(isAssistant: true),
              onSnooze: _snooze,
              onClose: _close,
            ),
            if (_snoozeLabel != null || _isClosed)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.page,
                  0,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _isClosed ? AppColors.neutralTint : AppColors.blueTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _isClosed ? 'المحادثة مقفولة' : _snoozeLabel!,
                  style: AppTypography.captionStrong.copyWith(fontSize: 11),
                ),
              ),
            Expanded(
              child: FutureBuilder<ConversationThread>(
                future: _thread,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<ConversationThread> snapshot,
                    ) {
                      final ConversationThread? thread = snapshot.data;
                      if (thread == null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        );
                      }
                      final List<ChatEntry> entries = <ChatEntry>[
                        ...thread.entries,
                        ..._added,
                      ];
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.xs,
                          AppSpacing.page,
                          AppSpacing.sm,
                        ),
                        children: <Widget>[
                          for (final ChatEntry entry in entries)
                            ChatEntryBubble(entry: entry),
                        ],
                      );
                    },
              ),
            ),
            ChatComposer(
              controller: _controller,
              isNote: _isNote,
              onModeChanged: (bool value) => setState(() => _isNote = value),
              onSend: _send,
              onSuggestReply: _suggestReply,
              onSummarize: _summarize,
              onCannedReplies: _pickCanned,
              onAttach: () {},
            ),
          ],
        ),
      ),
    );
  }
}

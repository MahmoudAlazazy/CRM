import '../../leads/data/mock_leads_data.dart';
import '../domain/conversation.dart';

/// Demo inbox, consistent with the leads already used across the app.
abstract final class MockConversationData {
  static const String mariamConversationId = 'conv-mariam';

  static const Conversation mariamConversation = Conversation(
    id: mariamConversationId,
    leadId: MockLeadsData.mariamId,
    leadName: MockLeadsData.mariamName,
    initial: 'م',
    lastMessage: 'لو فيه شقة 140 متر في التجمع بحدود 4,8 مليون يبقى تمام',
    timeLabel: '9:12 ص',
    channel: ConversationChannel.whatsapp,
    stage: 'تم التواصل',
    ownerName: 'عمر حسن',
    unreadCount: 2,
    isMine: true,
    isHelping: false,
    isUnassigned: false,
    isSnoozed: false,
    isClosed: false,
  );

  static const List<Conversation> conversations = <Conversation>[
    mariamConversation,
    Conversation(
      id: 'conv-ahmed',
      leadId: 'lead-ahmed',
      leadName: 'أحمد سامي',
      initial: 'أ',
      lastMessage: 'بكام المتر في الشيخ زايد؟',
      timeLabel: '8:40 ص',
      channel: ConversationChannel.whatsapp,
      stage: 'جديد',
      ownerName: 'سلمى ناصر',
      unreadCount: 0,
      isMine: false,
      isHelping: true,
      isUnassigned: false,
      isSnoozed: false,
      isClosed: false,
    ),
    Conversation(
      id: 'conv-nada',
      leadId: 'lead-nada',
      leadName: 'ندي محمود',
      initial: 'ن',
      lastMessage: 'أأكد المعاينة بكرة الصبح',
      timeLabel: 'أمس',
      channel: ConversationChannel.whatsapp,
      stage: 'معاينة',
      ownerName: 'عمر حسن',
      unreadCount: 0,
      isMine: false,
      isHelping: false,
      isUnassigned: true,
      isSnoozed: false,
      isClosed: false,
    ),
    Conversation(
      id: 'conv-youssef',
      leadId: 'lead-youssef',
      leadName: 'يوسف بدر',
      initial: 'ي',
      lastMessage: 'هكلمك بعد ما أشوف الأوراق',
      timeLabel: 'أمس',
      channel: ConversationChannel.whatsapp,
      stage: 'تفاوض',
      ownerName: 'سلمى ناصر',
      unreadCount: 0,
      isMine: false,
      isHelping: false,
      isUnassigned: false,
      isSnoozed: true,
      isClosed: false,
    ),
    Conversation(
      id: 'conv-hana',
      leadId: 'lead-hana',
      leadName: 'هنا فتحي',
      initial: 'ه',
      lastMessage: 'تم، شكراً',
      timeLabel: 'الأسبوع اللي فات',
      channel: ConversationChannel.whatsapp,
      stage: 'تعاقد',
      ownerName: 'عمر حسن',
      unreadCount: 0,
      isMine: false,
      isHelping: false,
      isUnassigned: false,
      isSnoozed: false,
      isClosed: true,
    ),
  ];

  static const ConversationThread mariamThread = ConversationThread(
    conversation: mariamConversation,
    snoozedLabel: null,
    entries: <ChatEntry>[
      ChatEntry(
        kind: ChatEntryKind.event,
        text: 'اتغيرت المرحلة لـ تم التواصل · عمر حسن',
        timeLabel: 'أمس 4:35 م',
      ),
      ChatEntry(
        kind: ChatEntryKind.incoming,
        text: 'مساء الخير، أنا مريم من إعلان التجمع',
        timeLabel: 'أمس 4:40 م',
      ),
      ChatEntry(
        kind: ChatEntryKind.outgoing,
        text: 'أهلاً مريم، تحت أمري. بتدوري على شقة ولا فيلا؟',
        timeLabel: 'أمس 4:41 م',
      ),
      ChatEntry(
        kind: ChatEntryKind.incoming,
        text: 'شقة 140 متر، والتسليم خلال سنة',
        timeLabel: 'أمس 4:43 م',
      ),
      ChatEntry(
        kind: ChatEntryKind.internalNote,
        text: '@سلمى شوفي الوحدات المتاحة في التجمع قبل ما أبعت',
        timeLabel: 'أمس 4:45 م',
        authorName: 'عمر حسن',
      ),
      ChatEntry(
        kind: ChatEntryKind.aiSummary,
        text: 'مريم عايزة شقة 140م في التجمع الخامس، ميزانية لحد 4,8 مليون، تفضّل التقسيط بمقدم 600 ألف.',
        timeLabel: 'النهارده',
      ),
      ChatEntry(
        kind: ChatEntryKind.incoming,
        text: 'لو فيه شقة 140 متر في التجمع بحدود 4,8 مليون يبقى تمام',
        timeLabel: '9:12 ص',
      ),
    ],
  );
}

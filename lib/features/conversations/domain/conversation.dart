/// Channel a conversation arrives from. Phase 1 ships WhatsApp only.
enum ConversationChannel { whatsapp, facebook, instagram, website }

/// Inbox tabs shown above the conversation list.
enum ConversationFilter { all, mine, helping, unassigned, snoozed, closed }

/// Message kinds rendered inside a thread.
enum ChatEntryKind { incoming, outgoing, internalNote, event, aiSummary }

/// One row of the conversation list.
class Conversation {
  const Conversation({
    required this.id,
    required this.leadId,
    required this.leadName,
    required this.initial,
    required this.lastMessage,
    required this.timeLabel,
    required this.channel,
    required this.stage,
    required this.ownerName,
    required this.unreadCount,
    required this.isMine,
    required this.isHelping,
    required this.isUnassigned,
    required this.isSnoozed,
    required this.isClosed,
  });

  final String id;
  final String leadId;
  final String leadName;
  final String initial;
  final String lastMessage;
  final String timeLabel;
  final ConversationChannel channel;
  final String stage;
  final String ownerName;
  final int unreadCount;
  final bool isMine;
  final bool isHelping;
  final bool isUnassigned;
  final bool isSnoozed;
  final bool isClosed;

  bool matches(ConversationFilter filter) => switch (filter) {
    ConversationFilter.all => true,
    ConversationFilter.mine => isMine,
    ConversationFilter.helping => isHelping,
    ConversationFilter.unassigned => isUnassigned,
    ConversationFilter.snoozed => isSnoozed,
    ConversationFilter.closed => isClosed,
  };
}

/// One entry of the thread.
class ChatEntry {
  const ChatEntry({
    required this.kind,
    required this.text,
    required this.timeLabel,
    this.authorName,
  });

  final ChatEntryKind kind;
  final String text;
  final String timeLabel;
  final String? authorName;
}

/// A full thread plus the facts the header and the action bar need.
class ConversationThread {
  const ConversationThread({
    required this.conversation,
    required this.entries,
    required this.snoozedLabel,
  });

  final Conversation conversation;
  final List<ChatEntry> entries;

  /// Non-null when the conversation is snoozed, e.g. "هترجع بكرة الصبح".
  final String? snoozedLabel;
}

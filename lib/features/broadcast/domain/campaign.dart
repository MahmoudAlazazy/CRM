/// Where a bulk message campaign stands.
enum CampaignStatus { scheduled, sending, done }

/// One campaign row: status plus what happened to the messages.
class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.status,
    required this.audience,
    required this.sent,
    required this.delivered,
    required this.read,
    required this.replies,
    required this.sender,
    required this.scheduledAt,
  });

  final String id;
  final String name;
  final CampaignStatus status;
  final int audience;
  final int sent;
  final int delivered;
  final int read;
  final int replies;
  final String sender;
  final String scheduledAt;
}

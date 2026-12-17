import '../domain/campaign.dart';

/// Demo campaigns, consistent with the rest of the mock data.
abstract final class MockBroadcastData {
  static const List<Campaign> campaigns = <Campaign>[
    Campaign(
      id: 'cmp-1',
      name: 'عرض سكنا 2 — نهاية السنة',
      status: CampaignStatus.done,
      audience: 240,
      sent: 240,
      delivered: 236,
      read: 181,
      replies: 24,
      sender: 'رقم المبيعات',
      scheduledAt: 'النهارده 10:00 ص',
    ),
    Campaign(
      id: 'cmp-2',
      name: 'دعوة معاينة مشروع بيزنس',
      status: CampaignStatus.sending,
      audience: 120,
      sent: 64,
      delivered: 64,
      read: 41,
      replies: 6,
      sender: 'رقم المبيعات',
      scheduledAt: 'النهارده 12:00 م',
    ),
    Campaign(
      id: 'cmp-3',
      name: 'تذكير عملاء التجمع',
      status: CampaignStatus.scheduled,
      audience: 85,
      sent: 0,
      delivered: 0,
      read: 0,
      replies: 0,
      sender: 'رقم الفريق',
      scheduledAt: 'بكرة 9:00 ص',
    ),
  ];
}

import '../../leads/data/mock_leads_data.dart';
import '../domain/home_overview.dart';
import '../domain/home_repository.dart';

/// In-memory demo data. No network calls in phase 1.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<HomeOverview> fetchOverview() async {
    return const HomeOverview(
      dateLabel: 'الخميس، ١٧ ديسمبر',
      greeting: 'صباح الخير يا عمر',
      agendaNote: 'عندك معاينة النهارده الساعة ١٢:٣٠ م.',
      stats: <HomeStat>[
        HomeStat(value: '٨', label: 'عملاء جدد', kind: HomeStatKind.newLeads),
        HomeStat(
          value: '٣',
          label: 'مهام مستحقة',
          kind: HomeStatKind.pendingTasks,
        ),
        HomeStat(
          value: '١',
          label: 'معاينة اليوم',
          kind: HomeStatKind.todayViewing,
        ),
      ],
      goal: MonthlyGoal(
        title: 'هدف الشهر',
        subtitle: 'معاينة نسبة الإنجاز',
        percentLabel: '٪٦٨',
        progress: 0.68,
      ),
      activities: <ActivityItem>[
        ActivityItem(
          title: 'تم التواصل مع ${MockLeadsData.mariamName}',
          meta: 'عمر حسن · من ٣٠ دقيقة',
          kind: ActivityKind.call,
        ),
        ActivityItem(
          title: 'طلب جديد من موقع سكنا',
          meta: 'أحمد سامي · من ساعة',
          kind: ActivityKind.leadRequest,
        ),
        ActivityItem(
          title: 'تأكيد معاينة ندي محمود',
          meta: 'التجمع الخامس · النهارده',
          kind: ActivityKind.viewing,
        ),
      ],
    );
  }
}

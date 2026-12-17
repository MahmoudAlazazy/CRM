import '../../leads/data/mock_leads_data.dart';
import '../domain/home_overview.dart';
import '../domain/home_repository.dart';

/// In-memory demo data. No network calls in phase 1.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<HomeOverview> fetchOverview() async {
    return const HomeOverview(
      dateLabel: 'الخميس، 17 ديسمبر',
      greeting: 'صباح الخير يا عمر',
      agendaNote: 'عندك معاينة النهارده الساعة 12:30 م.',
      stats: <HomeStat>[
        HomeStat(value: '8', label: 'عملاء جدد', kind: HomeStatKind.newLeads),
        HomeStat(
          value: '3',
          label: 'مهام مستحقة',
          kind: HomeStatKind.pendingTasks,
        ),
        HomeStat(
          value: '1',
          label: 'معاينة اليوم',
          kind: HomeStatKind.todayViewing,
        ),
      ],
      goal: MonthlyGoal(
        title: 'هدف الشهر',
        subtitle: 'معاينة نسبة الإنجاز',
        percentLabel: '٪68',
        progress: 0.68,
      ),
      activities: <ActivityItem>[
        ActivityItem(
          title: 'تم التواصل مع ${MockLeadsData.mariamName}',
          meta: 'عمر حسن · من 30 دقيقة',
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

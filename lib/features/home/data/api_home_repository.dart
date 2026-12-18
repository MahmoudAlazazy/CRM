import '../../../core/api/api_client.dart';
import '../domain/home_overview.dart';
import '../domain/home_repository.dart';

/// The home screen, entirely from the server.
///
/// `GET /dashboard/summary` answers the three counters and the recent activity
/// for the signed-in company; `GET /goals/current` answers the monthly target
/// and the percentage, which the server computes from closed-won deals. Nothing
/// on this screen is demo data: a company with no work yet sees zeros and an
/// empty activity list, and says so.
class ApiHomeRepository implements HomeRepository {
  ApiHomeRepository(this._client);

  final ApiClient _client;

  @override
  Future<HomeOverview> fetchOverview() async {
    try {
      final List<ApiResponse> answers = await Future.wait(<Future<ApiResponse>>[
        _client.get('/dashboard/summary'),
        _client.get('/goals/current'),
      ]);
      final Map<String, dynamic> summary = answers[0].asObject;
      final Map<String, dynamic> goal = answers[1].asObject;
      final Map<String, dynamic> stats =
          (summary['stats'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final List<dynamic> activity =
          (summary['recentActivity'] as List<dynamic>?) ?? <dynamic>[];

      final int newLeads = _int(stats['newLeads']);
      final int dueTasks = _int(stats['dueTasks']);
      final int viewings = _int(stats['todayViewings']);

      return HomeOverview(
        dateLabel: '',
        greeting: '',
        agendaNote: _agendaNote(viewings),
        stats: <HomeStat>[
          HomeStat(value: '$newLeads', label: 'عملاء جدد', kind: HomeStatKind.newLeads),
          HomeStat(value: '$dueTasks', label: 'مهام مستحقة', kind: HomeStatKind.pendingTasks),
          HomeStat(value: '$viewings', label: 'معاينة اليوم', kind: HomeStatKind.todayViewing),
        ],
        goal: _goalFrom(goal),
        activities: activity
            .whereType<Map<String, dynamic>>()
            .map(_activityFrom)
            .toList(growable: false),
      );
    } catch (_) {
      // No server answer, a timeout, a body we did not expect: the screen says
      // it could not load rather than showing numbers nobody computed.
      return const HomeOverview(
        dateLabel: '',
        greeting: '',
        agendaNote: 'تعذّر تحميل أرقام النهارده.',
        stats: <HomeStat>[
          HomeStat(value: '—', label: 'عملاء جدد', kind: HomeStatKind.newLeads),
          HomeStat(value: '—', label: 'مهام مستحقة', kind: HomeStatKind.pendingTasks),
          HomeStat(value: '—', label: 'معاينة اليوم', kind: HomeStatKind.todayViewing),
        ],
        goal: MonthlyGoal(
          title: 'هدف الشهر',
          subtitle: 'تعذّر تحميل الهدف',
          percentLabel: '—',
          progress: 0,
        ),
        activities: <ActivityItem>[],
      );
    }
  }

  static MonthlyGoal _goalFrom(Map<String, dynamic> goal) {
    final bool hasGoal = goal['hasGoal'] == true;
    final int percent = _int(goal['progressPercent']);
    final double target = _num(goal['target']);
    final double achieved = _num(goal['achieved']);
    return MonthlyGoal(
      title: 'هدف الشهر',
      subtitle: hasGoal ? '${_amount(achieved)} من ${_amount(target)}' : 'مفيش هدف متسجل',
      percentLabel: hasGoal ? '٪$percent' : '—',
      progress: hasGoal ? (percent / 100).clamp(0.0, 1.0) : 0,
    );
  }

  static ActivityItem _activityFrom(Map<String, dynamic> row) {
    final String type = '${row['type'] ?? ''}';
    final String lead = '${row['leadName'] ?? ''}';
    final String detail = '${row['detail'] ?? ''}';
    final String title = '${row['title'] ?? ''}';
    final String when = _since(DateTime.tryParse('${row['occurredAt'] ?? ''}')?.toLocal());
    final String who = lead.isNotEmpty ? lead : detail;
    return ActivityItem(
      title: title.isEmpty ? 'نشاط' : title,
      meta: who.isEmpty ? when : '$who · $when',
      kind: switch (type) {
        'call' => ActivityKind.call,
        'viewing' => ActivityKind.viewing,
        _ => ActivityKind.leadRequest,
      },
    );
  }

  static String _agendaNote(int viewings) {
    if (viewings == 0) return 'مفيش معاينات متسجلة النهارده.';
    if (viewings == 1) return 'عندك معاينة واحدة النهارده.';
    return 'عندك $viewings معاينات النهارده.';
  }

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;

  static double _num(Object? value) => (value as num?)?.toDouble() ?? 0;

  static String _since(DateTime? at) {
    if (at == null) return '';
    final Duration diff = DateTime.now().difference(at);
    if (diff.inMinutes < 2) return 'دلوقتي';
    if (diff.inMinutes < 60) return 'من ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'من ${diff.inHours} ساعة';
    return 'من ${diff.inDays} يوم';
  }

  static String _amount(double value) {
    final String digits = value.round().toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('٬');
      out.write(digits[i]);
    }
    return out.toString();
  }
}

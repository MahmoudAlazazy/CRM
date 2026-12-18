import '../../../core/api/api_client.dart';
import '../domain/home_overview.dart';
import '../domain/home_repository.dart';
import 'mock_home_repository.dart';

/// The home screen as the server knows it.
///
/// Only the monthly goal is live in this phase: it comes from
/// `GET /goals/current`, where the percentage is computed from closed-won deals.
/// Everything else still reads the demo repository, so the screen looks the same
/// while the number on the card stops being a placeholder.
class ApiHomeRepository implements HomeRepository {
  ApiHomeRepository(this._client, {HomeRepository fallback = const MockHomeRepository()})
      : _fallback = fallback;

  final ApiClient _client;
  final HomeRepository _fallback;

  @override
  Future<HomeOverview> fetchOverview() async {
    final HomeOverview base = await _fallback.fetchOverview();
    try {
      final ApiResponse response = await _client.get('/goals/current');
      final Map<String, dynamic> data = response.asObject;
      final bool hasGoal = data['hasGoal'] == true;
      final int percent = (data['progressPercent'] as num?)?.toInt() ?? 0;
      final double target = (data['target'] as num?)?.toDouble() ?? 0;
      final double achieved = (data['achieved'] as num?)?.toDouble() ?? 0;
      return HomeOverview(
        dateLabel: base.dateLabel,
        greeting: base.greeting,
        agendaNote: base.agendaNote,
        stats: base.stats,
        activities: base.activities,
        goal: MonthlyGoal(
          title: base.goal.title,
          subtitle: hasGoal
              ? '${_amount(achieved)} من ${_amount(target)}'
              : 'مفيش هدف متسجل',
          percentLabel: hasGoal ? '٪$percent' : '—',
          progress: hasGoal ? (percent / 100).clamp(0.0, 1.0) : 0,
        ),
      );
    } catch (_) {
      // No server answer, a body we did not expect, a timeout: the screen keeps
      // rendering. The goal card says it could not load rather than showing a
      // number nobody computed.
      return HomeOverview(
        dateLabel: base.dateLabel,
        greeting: base.greeting,
        agendaNote: base.agendaNote,
        stats: base.stats,
        activities: base.activities,
        goal: MonthlyGoal(
          title: base.goal.title,
          subtitle: 'تعذّر تحميل الهدف',
          percentLabel: '—',
          progress: 0,
        ),
      );
    }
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

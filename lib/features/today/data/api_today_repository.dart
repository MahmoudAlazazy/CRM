import '../../../core/api/api_client.dart';
import '../../agenda/domain/agenda_labels.dart';
import '../domain/today_repository.dart';
import '../domain/today_task.dart';
import '../domain/today_work.dart';

/// «شغل النهارده» read from the server.
///
/// `GET /today` answers the tasks assigned to the signed-in person plus the
/// month numbers and the team rank the server counts from rows.
/// `PATCH /tasks/:id` is what the completion box calls; the screen only moves
/// the tick after the server has answered.
class ApiTodayRepository implements TodayRepository {
  ApiTodayRepository(this._client);

  final ApiClient _client;

  static TodayTaskKind _kind(String? raw) => switch (raw) {
    'viewing' => TodayTaskKind.viewing,
    'call' || 'follow_up' || 'meeting' => TodayTaskKind.followUp,
    _ => TodayTaskKind.system,
  };

  @override
  Future<TodayWork> getTodayWork() async {
    final ApiResponse response = await _client.get('/today');
    final Map<String, dynamic> body = response.asObject;
    final Map<String, dynamic> stats =
        (body['stats'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic>? manager =
        body['manager'] as Map<String, dynamic>?;
    final List<dynamic> rows =
        (body['tasks'] as List<dynamic>?) ?? <dynamic>[];

    return TodayWork(
      monthLeads: _int(stats['monthLeads']),
      monthDeals: _int(stats['monthDeals']),
      replySeconds: _int(stats['replySeconds']),
      teamRank: _int(stats['teamRank']),
      teamSize: _int(stats['teamSize']),
      managerMessage: manager?['message'] as String?,
      managerName: manager == null
          ? null
          : _managerLabel(
              (manager['name'] as String?) ?? '',
              (manager['jobTitle'] as String?) ?? '',
            ),
      tasks: rows
          .whereType<Map<String, dynamic>>()
          .map(_taskFrom)
          .toList(growable: false),
    );
  }

  @override
  Future<TodayTask> setTaskDone(TodayTask task, bool done) async {
    final ApiResponse response = await _client.patch(
      '/tasks/${task.id}',
      body: <String, Object?>{'status': done ? 'done' : 'open'},
    );
    return _taskFrom(response.asObject);
  }

  static String _managerLabel(String name, String jobTitle) =>
      jobTitle.isEmpty ? name : '$name · $jobTitle';

  static int _int(Object? raw) => switch (raw) {
    final num value => value.round(),
    final String value => int.tryParse(value) ?? 0,
    _ => 0,
  };

  TodayTask _taskFrom(Map<String, dynamic> row) {
    final DateTime? dueAt = DateTime.tryParse('${row['dueAt'] ?? ''}')?.toLocal();
    final Map<String, dynamic>? lead = row['lead'] as Map<String, dynamic>?;
    final bool done = row['status'] == 'done';
    final String meta = lead == null
        ? ((row['description'] as String?) ?? '')
        : <String>[
            (lead['fullName'] as String?) ?? '',
            (lead['reference'] as String?) ?? '',
          ].where((String part) => part.isNotEmpty).join(' · ');

    return TodayTask(
      id: '${row['id']}',
      kind: _kind(row['type'] as String?),
      title: (row['title'] as String?) ?? '',
      meta: meta,
      time: dueAt == null ? '' : agendaTimeLabel(dueAt),
      isLate: !done && dueAt != null && dueAt.isBefore(DateTime.now()),
      isDone: done,
    );
  }
}

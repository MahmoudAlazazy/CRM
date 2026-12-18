import '../../../core/api/api_client.dart';
import '../domain/workflow.dart';

/// The automation rules and their run log, read from the server.
class ApiWorkflowsRepository {
  ApiWorkflowsRepository(this._client);

  final ApiClient _client;

  Future<List<dynamic>> _rows(String path) async {
    final ApiResponse response = await _client.get(path);
    return (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
  }

  Future<List<WorkflowRule>> rules() async {
    final List<dynamic> rows = await _rows('/workflows');
    final Map<String, int> runCounts = <String, int>{};
    for (final dynamic run in await _rows('/workflows/runs?limit=200')) {
      final String id = (run as Map<String, dynamic>)['workflowId'] as String;
      runCounts[id] = (runCounts[id] ?? 0) + 1;
    }
    return rows.map((dynamic row) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;
      final List<dynamic> actions = (map['actions'] as List<dynamic>?) ?? <dynamic>[];
      final Map<String, dynamic> conditions =
          (map['conditions'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      return WorkflowRule(
        id: map['id'] as String,
        name: (map['name'] as String?) ?? '',
        enabled: (map['enabled'] as bool?) ?? false,
        runs: runCounts[map['id']] ?? 0,
        steps: <WorkflowStep>[
          WorkflowStep(
            kind: 'لما',
            title: _triggerLabel((map['trigger'] as String?) ?? ''),
            detail: _conditionsLabel(conditions),
          ),
          for (final dynamic action in actions)
            WorkflowStep(
              kind: 'اعمل',
              title: _actionLabel((action as Map<String, dynamic>)['type'] as String? ?? ''),
              detail: _actionDetail(action),
            ),
        ],
      );
    }).toList();
  }

  /// The run log: what fired, when, and what came of it.
  Future<List<(String, String, String, String)>> runs() async {
    final List<dynamic> rows = await _rows('/workflows/runs?limit=30');
    return rows.map((dynamic row) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;
      final String at = (map['ranAt'] as String?) ?? '';
      final DateTime? when = DateTime.tryParse(at)?.toLocal();
      return (
        (map['workflowName'] as String?) ?? '',
        (map['trigger'] as String?) ?? '',
        (map['status'] as String?) ?? '',
        when == null
            ? ''
            : '${when.day}/${when.month} ${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}',
      );
    }).toList();
  }

  Future<void> create({
    required String name,
    required String trigger,
    required List<Map<String, Object?>> actions,
  }) async {
    await _client.post('/workflows', body: <String, Object?>{
      'name': name,
      'trigger': trigger,
      'actions': actions,
    });
  }

  Future<void> setEnabled(String id, bool enabled) async {
    await _client.patch('/workflows/$id', body: <String, Object?>{'enabled': enabled});
  }

  Future<void> remove(String id) async {
    await _client.delete('/workflows/$id');
  }

  static String _triggerLabel(String trigger) => switch (trigger) {
    'lead.created' => 'ليد جديد',
    'lead.stage_changed' => 'مرحلة الليد اتغيرت',
    'lead.no_reply_days' => 'ليد من غير رد',
    'unit.booked' => 'وحدة اتحجزت',
    _ => trigger,
  };

  static String _conditionsLabel(Map<String, dynamic> conditions) {
    final List<String> parts = <String>[
      if ((conditions['stageKey'] as String?)?.isNotEmpty ?? false)
        'مرحلة ${conditions['stageKey']}',
      if ((conditions['source'] as String?)?.isNotEmpty ?? false)
        'مصدر ${conditions['source']}',
      if (conditions['minBudget'] != null) 'ميزانية من ${conditions['minBudget']}',
      if (conditions['maxBudget'] != null) 'ميزانية لحد ${conditions['maxBudget']}',
    ];
    return parts.isEmpty ? 'من غير شروط' : parts.join(' · ');
  }

  static String _actionLabel(String type) => switch (type) {
    'assign_owner' => 'تعيين مسؤول',
    'create_task' => 'إنشاء مهمة',
    'notify' => 'تنبيه',
    'change_stage' => 'نقل المرحلة',
    'send_reply' => 'إرسال رد جاهز',
    _ => type,
  };

  static String _actionDetail(Map<String, dynamic> action) {
    if (action['title'] != null) return '${action['title']}';
    if (action['message'] != null) return '${action['message']}';
    if (action['roleKey'] != null) return 'دور ${action['roleKey']}';
    if (action['stageKey'] != null) return 'إلى ${action['stageKey']}';
    return '';
  }
}

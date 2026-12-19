import 'dart:convert';
import 'dart:typed_data';

import '../../../core/api/api_client.dart';
import '../domain/audit_row.dart';
import '../domain/staff_row.dart';

/// Team administration against the server: roles and invitations.
class ApiTeamRepository {
  ApiTeamRepository(this._client);

  final ApiClient _client;

  /// The team as the server knows it: who is on it, their role and their state.
  Future<List<StaffRow>> fetchStaff() async {
    final ApiResponse response = await _client.get('/memberships');
    final List<dynamic> rows =
        response.asList;
    return rows.map((dynamic raw) {
      final Map<String, dynamic> row = raw as Map<String, dynamic>;
      final Map<String, dynamic> user =
          (row['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final Map<String, dynamic> role =
          (row['role'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final String status = '${row['status'] ?? ''}';
      final DateTime? lastSeen =
          DateTime.tryParse('${row['lastSeenAt'] ?? ''}')?.toLocal();
      return (
        name: '${user['fullName'] ?? user['email'] ?? ''}',
        role: '${role['name'] ?? role['key'] ?? ''}',
        team: '${row['jobTitle'] ?? '—'}',
        status: switch (status) {
          'active' => 'نشط',
          'invited' => 'دعوة مبعوتة',
          'suspended' => 'موقوف',
          _ => status,
        },
        lastSeen: lastSeen == null ? 'لسه مادخلش' : _since(lastSeen),
      );
    }).toList();
  }

  static String _since(DateTime at) {
    final Duration diff = DateTime.now().difference(at);
    if (diff.inMinutes < 2) return 'دلوقتي';
    if (diff.inMinutes < 60) return 'من ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'من ${diff.inHours} ساعة';
    return 'من ${diff.inDays} يوم';
  }

  /// The settings audit log, newest first, with the actor's name filled in.
  ///
  /// [entityType] and [from] are answered by the server, so the rows on screen
  /// are the rows the server chose, not a client-side slice of them.
  Future<List<AuditRow>> fetchAudit({
    String? entityType,
    DateTime? from,
  }) async {
    final ApiResponse response = await _client.get(
      '/audit-events',
      query: <String, Object?>{
        'limit': 50,
        if (entityType != null && entityType.isNotEmpty) 'entityType': entityType,
        if (from != null) 'from': from.toUtc().toIso8601String(),
      },
    );
    final List<dynamic> rows =
        response.asList;
    Map<String, String> names = <String, String>{};
    try {
      final ApiResponse staff = await _client.get('/memberships');
      final List<dynamic> list =
          staff.asList;
      names = <String, String>{
        for (final dynamic raw in list)
          if (raw is Map<String, dynamic>)
            '${raw['id']}': '${(raw['user'] as Map<String, dynamic>?)?['fullName'] ?? ''}',
      };
    } on ApiException {
      names = <String, String>{};
    }
    return rows.map((dynamic raw) {
      final Map<String, dynamic> row = raw as Map<String, dynamic>;
      final DateTime? at = DateTime.tryParse('${row['createdAt'] ?? ''}')?.toLocal();
      return (
        actor: names['${row['actorMembershipId']}'] ?? 'النظام',
        what: _actionLabel('${row['action'] ?? ''}'),
        detail: _actionDetail(row),
        when: at == null ? '' : _stamp(at),
      );
    }).toList();
  }

  static String _actionLabel(String action) => switch (action) {
        'appointment.create' => 'حجز ميعاد',
        'appointment.update' => 'عدّل ميعاد',
        'lead.create' => 'أضاف عميل',
        'lead.update' => 'عدّل عميل',
        'lead.import' => 'استورد عملاء',
        'membership.invite' => 'دعا موظف',
        'role.create' => 'أنشأ دور',
        'settings.update' => 'غيّر إعداد',
        _ => action,
      };

  static String _actionDetail(Map<String, dynamic> row) {
    final String entity = '${row['entityType'] ?? ''}';
    final Object? changed = row['changedFields'];
    if (changed is Map && changed.isNotEmpty) {
      return '${entity.isNotEmpty ? '$entity · ' : ''}${changed.keys.take(3).join('، ')}';
    }
    final String id = '${row['entityId'] ?? ''}';
    return entity.isNotEmpty ? '$entity${id.isEmpty ? '' : ' · ${id.substring(0, 8)}'}' : '—';
  }

  static String _stamp(DateTime at) {
    final Duration diff = DateTime.now().difference(at);
    if (diff.inMinutes < 60) return 'من ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'النهارده ${at.hour % 12 == 0 ? 12 : at.hour % 12}:${at.minute.toString().padLeft(2, '0')} ${at.hour < 12 ? 'ص' : 'م'}';
    if (diff.inDays < 2) return 'امبارح ${at.hour % 12 == 0 ? 12 : at.hour % 12}:${at.minute.toString().padLeft(2, '0')} ${at.hour < 12 ? 'ص' : 'م'}';
    return '${at.day} ${_months[at.month - 1]}';
  }

  static const List<String> _months = <String>[
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  Future<void> createRole({required String name, String? description}) async {
    await _client.post('/roles', body: <String, Object?>{
      'name': name,
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
  }

  /// Adds a stage to the company's first pipeline (the default board).
  Future<void> createStage(String name) async {
    final ApiResponse pipelines = await _client.get('/pipelines');
    final List<dynamic> list =
        pipelines.asList;
    if (list.isEmpty) {
      throw ApiException(
        statusCode: 404,
        code: 'NOT_FOUND',
        message: 'مفيش مسار بيع في الشركة.',
      );
    }
    final String pipelineId = (list.first as Map<String, dynamic>)['id'] as String;
    await _client.post('/pipelines/$pipelineId/stages', body: <String, Object?>{
      'name': name.trim(),
    });
  }

  /// The stored logo, if the company has one: its id and its bytes.
  Future<Uint8List?> logo() async {
    final ApiResponse current = await _client.get('/files/logo');
    final Map<String, dynamic> data = current.asObject;
    final Map<String, dynamic>? logo = data['logo'] as Map<String, dynamic>?;
    if (logo == null) {
      return null;
    }
    final String id = logo['id'] as String;
    return _client.getBytes('/files/$id');
  }

  /// The company's branches, newest last.
  Future<List<(String, String)>> branches() async {
    final ApiResponse response = await _client.get('/branches');
    final List<dynamic> rows =
        response.asList;
    return rows
        .map((dynamic row) {
          final Map<String, dynamic> map = row as Map<String, dynamic>;
          return (
            map['id'] as String,
            (map['city'] as String?)?.isNotEmpty == true
                ? '${map['name']} — ${map['city']}'
                : map['name'] as String,
          );
        })
        .toList();
  }

  Future<void> addBranch(String name) async {
    await _client.post('/branches', body: <String, Object?>{'name': name.trim()});
  }

  Future<void> deleteBranch(String id) async {
    await _client.delete('/branches/$id');
  }

  /// Stores the company logo on the server.
  Future<void> uploadLogo(Uint8List bytes) async {
    await _client.post('/files/logo', body: <String, Object?>{
      'filename': 'company-logo.png',
      'mimeType': 'image/png',
      'base64': base64Encode(bytes),
    });
  }

  /// Adds a canned reply the team can reuse.
  Future<void> createReply({required String title, required String body}) async {
    await _client.post('/settings/replies', body: <String, Object?>{
      'title': title.trim(),
      'body': body.trim(),
    });
  }

  /// Adds an extra field to the lead record.
  Future<void> createField(String labelAr) async {
    await _client.post('/settings/fields', body: <String, Object?>{
      'labelAr': labelAr.trim(),
    });
  }

  /// Creates a task on today's list.
  Future<void> createTask(String title) async {
    await _client.post('/tasks', body: <String, Object?>{'title': title.trim()});
  }

  Future<void> invite({required String email, required String roleKey}) async {
    await _client.post('/memberships/invite', body: <String, Object?>{
      'email': email.trim(),
      'roleKey': roleKey,
    });
  }
}

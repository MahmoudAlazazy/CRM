import '../../../core/api/api_client.dart';
import '../domain/project.dart';
import '../domain/projects_repository.dart';

/// Projects, their units and the matching, read from the server.
class ApiProjectsRepository implements ProjectsRepository {
  ApiProjectsRepository(this._client);

  final ApiClient _client;

  /// Units already sent to a customer in this session; the server has no
  /// message log for them yet.
  final Set<String> _sent = <String>{};

  Future<List<Map<String, dynamic>>> _rows(String path, {Map<String, Object?>? query}) async {
    final ApiResponse response = await _client.get(path, query: query);
    final List<dynamic> data =
        (response.asObject['data'] as List<dynamic>?) ?? <dynamic>[];
    return data.map((dynamic row) => row as Map<String, dynamic>).toList();
  }

  @override
  Future<List<Project>> fetchProjects() async {
    final List<Map<String, dynamic>> projects = await _rows('/projects');
    final List<Map<String, dynamic>> units = await _rows('/units');
    return projects.map((Map<String, dynamic> row) {
      final String id = row['id'] as String;
      final List<Map<String, dynamic>> mine = units
          .where((Map<String, dynamic> unit) => unit['projectId'] == id)
          .toList();
      final List<int> prices = mine
          .map((Map<String, dynamic> unit) =>
              int.tryParse('${unit['price'] ?? 0}') ?? 0)
          .toList();
      return Project(
        id: id,
        name: (row['name'] as String?) ?? '',
        developer: (row['developer'] as String?) ?? '',
        location: (row['city'] as String?) ?? '',
        minPrice: prices.isEmpty ? 0 : prices.reduce((int a, int b) => a < b ? a : b),
        totalUnits: mine.length,
        availableUnits: mine.where((Map<String, dynamic> u) => u['status'] == 'available').length,
        reservedUnits: mine.where((Map<String, dynamic> u) => u['status'] == 'reserved').length,
        soldUnits: mine.where((Map<String, dynamic> u) => u['status'] == 'sold').length,
      );
    }).toList();
  }

  Future<void> createProject(String name, String city) async {
    await _client.post('/projects', body: <String, Object?>{
      'name': name.trim(),
      if (city.trim().isNotEmpty) 'city': city.trim(),
    });
  }

  @override
  Future<List<Unit>> fetchUnits(String projectId) async {
    final List<Map<String, dynamic>> rows =
        await _rows('/units', query: <String, Object?>{'projectId': projectId});
    return rows.map(_unit).toList();
  }

  @override
  Future<List<UnitMatch>> fetchMatches(String customerName) async {
    final List<Map<String, dynamic>> leads =
        await _rows('/leads', query: <String, Object?>{'q': customerName, 'limit': 1});
    if (leads.isEmpty) {
      return <UnitMatch>[];
    }
    final String leadId = leads.first['id'] as String;
    final List<Map<String, dynamic>> units = await _rows('/units/match/$leadId');
    return units.map((Map<String, dynamic> row) {
      final Unit unit = _unit(row);
      final int score = (row['score'] as num?)?.toInt() ?? 0;
      final List<String> why = <String>[
        if (score >= 2) 'نفس نوع الوحدة المطلوب',
        if ((row['projectName'] as String?)?.isNotEmpty ?? false)
          'في مشروع ${row['projectName']}',
        'سعرها ${unit.price} ج.م',
      ];
      return UnitMatch(
        unit: unit,
        score: score,
        reason: why.join(' · '),
        sent: _sent.contains(unit.code),
      );
    }).toList();
  }

  @override
  Future<void> markMatchSent(String unitCode) async => _sent.add(unitCode);

  Unit _unit(Map<String, dynamic> row) => Unit(
        code: (row['code'] as String?) ?? '',
        projectId: (row['projectId'] as String?) ?? '',
        type: (row['unitType'] as String?) ?? 'apartment',
        area: (int.tryParse('${row['areaSqm'] ?? 0}') ?? 0),
        floor: 0,
        price: int.tryParse('${row['price'] ?? 0}') ?? 0,
        downPayment: int.tryParse('${row['downPayment'] ?? 0}') ?? 0,
        installmentYears: (row['installmentYears'] as num?)?.toInt() ?? 0,
        status: switch (row['status']) {
          'reserved' => UnitStatus.reserved,
          'sold' => UnitStatus.sold,
          _ => UnitStatus.available,
        },
      );
}

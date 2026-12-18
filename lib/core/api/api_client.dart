import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart' show debugPrint;

/// A failure returned by the API, in the contract's shape:
/// `{ "error": { "code", "message", "fields", "requestId" } }`.
class ApiException implements Exception {
  ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.fields = const <String>[],
    this.requestId,
  });

  final int statusCode;
  final String code;
  final String message;
  final List<String> fields;
  final String? requestId;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode $code): $message';
}

/// A network failure: the server could not be reached or did not answer in time.
class ApiUnreachable implements Exception {
  const ApiUnreachable(this.message);

  final String message;

  @override
  String toString() => 'ApiUnreachable: $message';
}

/// One response from the API, already unwrapped from the envelope:
/// `{ "data": …, "page": {…}, "meta": { requestId, tenantId } }`.
class ApiResponse {
  const ApiResponse({this.data, this.page, this.meta});

  final Object? data;
  final Map<String, dynamic>? page;
  final Map<String, dynamic>? meta;

  Map<String, dynamic> get asObject => (data as Map<String, dynamic>?) ?? <String, dynamic>{};

  List<Map<String, dynamic>> get asList =>
      (data as List<dynamic>? ?? <dynamic>[]).cast<Map<String, dynamic>>();

  String? get requestId => meta?['requestId'] as String?;
}

/// The only place that talks HTTP. It knows the envelope, the error shape, the
/// bearer token and the single refresh-and-retry that a 401 deserves.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  String? accessToken;

  /// Called once when a request answers 401. Returns true when a new access token
  /// was obtained, in which case the request is retried exactly once.
  Future<bool> Function()? onUnauthorized;

  /// Called when the server refuses a write because the trial is over, so the
  /// app can say why on whatever screen the person is on.
  static void Function(ApiException error)? onTrialEnded;

  static const Duration _timeout = Duration(seconds: 20);

  Future<ApiResponse> get(String path, {Map<String, Object?>? query, bool auth = true}) =>
      _send('GET', path, query: query, auth: auth);

  Future<ApiResponse> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<ApiResponse> patch(String path, {Object? body, bool auth = true}) =>
      _send('PATCH', path, body: body, auth: auth);

  Future<ApiResponse> delete(String path, {bool auth = true}) =>
      _send('DELETE', path, auth: auth);

  /// Raw bytes, for an image the API serves rather than a JSON body.
  Future<Uint8List> getBytes(String path) async {
    final Uri uri = Uri.parse('$baseUrl$path');
    final Map<String, String> headers = <String, String>{
      if (accessToken != null) 'authorization': 'Bearer $accessToken',
    };
    if (baseUrl.isEmpty) {
      throw const ApiUnreachable(
        'التطبيق مش متظبّط على عنوان السيرفر. اتصل بالدعم أو أعد تثبيت النسخة الصح.',
      );
    }
    try {
      final http.Response response =
          await _http.get(uri, headers: headers).timeout(_timeout);
      if (response.statusCode >= 400) {
        throw ApiException(
          statusCode: response.statusCode,
          code: 'HTTP_${response.statusCode}',
          message: 'مقدرناش نجيب الصورة.',
        );
      }
      return response.bodyBytes;
    } on ApiException {
      rethrow;
    } catch (error) {
      debugPrint('API unreachable: GET $uri -> $error');
      throw const ApiUnreachable('تعذّر الاتصال بالسيرفر. راجع الإنترنت وجرّب تاني.');
    }
  }

  Future<ApiResponse> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    bool auth = true,
    bool retried = false,
  }) async {
    final Uri uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map(
        (String key, Object? value) => MapEntry<String, String>(key, '$value'),
      ),
    );

    final Map<String, String> headers = <String, String>{
      'accept': 'application/json',
      if (body != null) 'content-type': 'application/json',
      if (auth && accessToken != null) 'authorization': 'Bearer $accessToken',
    };

    if (baseUrl.isEmpty) {
      throw const ApiUnreachable(
        'التطبيق مش متظبّط على عنوان السيرفر. اتصل بالدعم أو أعد تثبيت النسخة الصح.',
      );
    }

    http.Response response;
    try {
      response = await _dispatch(method, uri, headers, body).timeout(_timeout);
    } on TimeoutException {
      throw const ApiUnreachable('السيرفر مش بيرد دلوقتي. جرّب تاني بعد شوية.');
    } catch (error) {
      // The technical detail belongs in the logs, not on a screen.
      debugPrint('API unreachable: $method $uri -> $error');
      throw const ApiUnreachable('تعذّر الاتصال بالسيرفر. راجع الإنترنت وجرّب تاني.');
    }

    if (response.statusCode == 401 && auth && !retried && onUnauthorized != null) {
      final bool refreshed = await onUnauthorized!();
      if (refreshed) {
        return _send(method, path, query: query, body: body, auth: auth, retried: true);
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return const ApiResponse();
      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return ApiResponse(
          data: decoded['data'],
          page: decoded['page'] as Map<String, dynamic>?,
          meta: decoded['meta'] as Map<String, dynamic>?,
        );
      }
      return ApiResponse(data: decoded);
    }

    final ApiException error = _error(response);
    if (error.statusCode == 402 && error.code == 'TRIAL_ENDED') {
      onTrialEnded?.call(error);
    }
    throw error;
  }

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) {
    final String? encoded = body == null ? null : jsonEncode(body);
    switch (method) {
      case 'GET':
        return _http.get(uri, headers: headers);
      case 'POST':
        return _http.post(uri, headers: headers, body: encoded);
      case 'PATCH':
        return _http.patch(uri, headers: headers, body: encoded);
      case 'DELETE':
        return _http.delete(uri, headers: headers);
      default:
        throw ArgumentError('Unsupported method $method');
    }
  }

  ApiException _error(http.Response response) {
    String code = 'UNKNOWN';
    String message = 'حدث خطأ غير متوقع، حاول مرة أخرى.';
    List<String> fields = const <String>[];
    String? requestId;

    try {
      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final Map<String, dynamic> error =
            (decoded['error'] as Map<String, dynamic>?) ?? <String, dynamic>{};
        code = (error['code'] as String?) ?? code;
        message = (error['message'] as String?) ?? message;
        requestId = error['requestId'] as String?;
        final Object? rawFields = error['fields'];
        if (rawFields is List<dynamic>) {
          fields = rawFields
              .map((Object? item) => item is Map<String, dynamic> ? '${item['field']}' : '$item')
              .toList();
        }
      }
    } catch (_) {
      // A non-JSON body (a proxy error page) keeps the generic message.
    }

    return ApiException(
      statusCode: response.statusCode,
      code: code,
      message: message,
      fields: fields,
      requestId: requestId,
    );
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// HTTP client for the authenticated REST API. MySQL credentials stay on the server.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );
  final http.Client _client = http.Client();
  String? _token;
  bool _initialized = false;

  bool get isInitialized => _initialized;
  bool get isAuthenticated => _token != null;

  Future<void> init() async {
    _initialized = true;
  }

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    final result = await _request(
      'POST',
      '/auth/login',
      body: {'identifier': identifier, 'password': password},
      authenticated: false,
    );
    _token = result['token'] as String?;
    if (_token == null) {
      throw const ApiException('The server did not start a session.');
    }
    return Map<String, dynamic>.from(result['user'] as Map);
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final result = await _request(
      'POST',
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      },
      authenticated: false,
    );
    return Map<String, dynamic>.from(result['user'] as Map);
  }

  Future<void> requestPasswordReset(String email) async {
    await _request(
      'POST',
      '/auth/forgot-password',
      body: {'email': email},
      authenticated: false,
    );
  }

  Future<void> resetPassword(String email, String code, String password) async {
    await _request(
      'POST',
      '/auth/reset-password',
      body: {'email': email, 'code': code, 'password': password},
      authenticated: false,
    );
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    await _request(
      'POST',
      '/auth/change-password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<Map<String, dynamic>> createAdminUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required bool isActive,
  }) async {
    final result = await _request(
      'POST',
      '/admin/users',
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'is_active': isActive,
      },
    );
    return Map<String, dynamic>.from(result);
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    await _request(
      'POST',
      '/admin/requests/${Uri.encodeComponent(requestId)}/status',
      body: {'status': status},
    );
  }

  Future<void> logout() async {
    _token = null;
  }

  Future<Map<String, List<Map<String, dynamic>>>> bootstrap() async {
    final result = await _request('GET', '/bootstrap');
    return result.map(
      (key, value) => MapEntry(
        key,
        List<Map<String, dynamic>>.from(
          (value as List).map((row) => Map<String, dynamic>.from(row as Map)),
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final queryParameters = <String, String>{};
    if (where != null) queryParameters['where'] = where;
    if (whereArgs != null) queryParameters['args'] = jsonEncode(whereArgs);
    if (orderBy != null) queryParameters['orderBy'] = orderBy;
    if (limit != null) queryParameters['limit'] = '$limit';
    final suffix = queryParameters.isEmpty
        ? ''
        : '?${Uri(queryParameters: queryParameters).query}';
    final rows = await _request(
      'GET',
      '/data/${Uri.encodeComponent(table)}$suffix',
    );
    return List<Map<String, dynamic>>.from(
      (rows['data'] as List)
          .map((row) => Map<String, dynamic>.from(row as Map)),
    );
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    await _request(
      'POST',
      '/data/${Uri.encodeComponent(table)}',
      body: values,
    );
    return 1;
  }

  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    required String where,
    required List<dynamic> whereArgs,
  }) async {
    final result = await _request(
      'PUT',
      '/data/${Uri.encodeComponent(table)}',
      body: {'values': values, 'where': where, 'whereArgs': whereArgs},
    );
    return (result['updated'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    if (authenticated && _token == null) {
      throw const ApiException('Please sign in to continue.');
    }

    final normalizedBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    final uri = Uri.parse('$normalizedBase$path');
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (authenticated) headers['Authorization'] = 'Bearer $_token';

    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed =
          await _client.send(request).timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 15));
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      if (decoded is! Map) {
        throw const ApiException('The server returned an invalid response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          decoded['error']?.toString() ??
              'The request failed (${response.statusCode}).',
        );
      }
      if (method == 'GET' && path.startsWith('/data/')) {
        return {'data': decoded};
      }
      return Map<String, dynamic>.from(decoded);
    } on http.ClientException {
      throw const ApiException(
        'Cannot reach the API. Check the server and API_BASE_URL connection.',
      );
    } on FormatException {
      throw const ApiException('The server returned an invalid response.');
    } on TimeoutException {
      throw const ApiException(
          'The API request timed out. Check the server connection and try again.');
    } on ApiException {
      rethrow;
    }
  }
}

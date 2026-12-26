import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client, FlutterSecureStorage? storage})
    : _client = client ?? http.Client(),
      _storage = storage ?? const FlutterSecureStorage(),
      baseUrl = _configuredBaseUrl.replaceFirst(RegExp(r'/+$'), '');

  static const _baseUrlOverride = String.fromEnvironment('API_BASE_URL');
  static const _tokenKey = 'campusevent_access_token';

  static String get _configuredBaseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  final http.Client _client;
  final FlutterSecureStorage _storage;
  final String baseUrl;

  Future<void> login(String email, String password) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/login'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decodeResponse(response);
    final token = body['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const ApiException(
        'The server returned an invalid login response.',
      );
    }
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> signup(String email, String password) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/signup'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    final body = _decodeResponse(response);
    final token = body['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const ApiException(
        'The server returned an invalid signup response.',
      );
    }
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> logout() => _storage.delete(key: _tokenKey);

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _client
        .get(Uri.parse('$baseUrl$path'), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) await logout();
    return _decodeResponse(response);
  }

  Future<Uint8List> getBytes(
    String path, {
    Map<String, String> queryParameters = const {},
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final response = await _client
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 30));
    if (response.statusCode == 401) await logout();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwResponse(response);
    }
    return response.bodyBytes;
  }

  Future<List<dynamic>> getList(String path) async {
    final response = await _client
        .get(Uri.parse('$baseUrl$path'), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) await logout();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwResponse(response);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List<dynamic>) {
      throw const ApiException('The server returned an invalid list response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> sendJson(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    headers['Content-Type'] = 'application/json';
    final request = http.Request(method, uri)
      ..headers.addAll(headers)
      ..body = jsonEncode(body ?? const <String, Object?>{});
    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode == 401) await logout();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwResponse(response);
    }
    if (response.body.isEmpty) return const {};
    return _decodeResponse(response);
  }

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: _tokenKey);
    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwResponse(response);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid response.');
    }
    return decoded;
  }

  Never _throwResponse(http.Response response) {
    String message = 'Request failed (${response.statusCode}).';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['error'] is String) {
        message = decoded['error'] as String;
      }
    } on FormatException {
      if (response.statusCode == 401) message = 'Invalid email or password.';
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}

final apiService = ApiService();

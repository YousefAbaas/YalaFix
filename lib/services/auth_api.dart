import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Central API configuration for the YalaFix customer Flutter app.
class ApiConfig {
  /// Override per build: flutter run --dart-define=API_BASE_URL=https://api.example.com
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://yalafix.147-45-79-108.sslip.io',
  );

  static Uri endpoint(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath');
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final Map<String, dynamic> details;

  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details = const {},
  });

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

class AuthUser {
  final String id;
  final String email;
  final String role;

  const AuthUser({required this.id, required this.email, required this.role});

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'role': role};
}

class AuthSession {
  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });
}


/// Minimal key-value store so session logic can be tested without platform plugins.
abstract class TokenStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemoryTokenStore implements TokenStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// JWT authentication for verified, active customer accounts.
/// Admin credentials are never embedded in the mobile application.
class AuthApi {
  AuthApi._()
      : _client = http.Client(),
        _store = const SecureTokenStore();

  /// Creates an instance with injected dependencies (used by unit tests).
  AuthApi.custom({required http.Client client, required TokenStore store})
      : _client = client,
        _store = store;

  static final AuthApi instance = AuthApi._();

  static const String _accessKey = 'yalafix.auth.access';
  static const String _refreshKey = 'yalafix.auth.refresh';
  static const String _userKey = 'yalafix.auth.user';

  final http.Client _client;
  final TokenStore _store;
  Future<String>? _refreshing;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _postJson('/api/v1/auth/login/', {
      'email': email.trim(),
      'password': password,
    });

    if (response.statusCode != 200) throw _toApiException(response);

    final decoded = _decodeObject(response.body);
    final access = decoded['access']?.toString();
    final refresh = decoded['refresh']?.toString();
    final userValue = decoded['user'];

    if (access == null || access.isEmpty ||
        refresh == null || refresh.isEmpty || userValue is! Map) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_auth_response',
        message: 'The server returned an incomplete authentication response.',
      );
    }

    final user = AuthUser.fromJson(Map<String, dynamic>.from(userValue));
    if (user.id.isEmpty || user.email.isEmpty || user.role.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_user_response',
        message: 'The server returned incomplete user information.',
      );
    }

    // This is the Customer client. Technician accounts use a separate app.
    if (user.role.toUpperCase() != 'CUSTOMER') {
      throw const ApiException(
        statusCode: 403,
        code: 'unsupported_role',
        message: 'This application is for customer accounts only.',
      );
    }

    await _saveSession(accessToken: access, refreshToken: refresh, user: user);
    return AuthSession(accessToken: access, refreshToken: refresh, user: user);
  }

  /// Exchanges the saved refresh token for a new access token.
  /// Call this when a protected API request reports an expired access token.
  Future<String> refreshAccessToken() async {
    final refresh = await _store.read(_refreshKey);
    if (refresh == null || refresh.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'missing_refresh_token',
        message: 'No saved session is available. Please sign in again.',
      );
    }

    final response = await _postJson('/api/v1/auth/token/refresh/', {
      'refresh': refresh,
    });
    if (response.statusCode != 200) {
      final error = _toApiException(response);
      if (response.statusCode == 400 || response.statusCode == 401) {
        await clearSession();
      }
      throw error;
    }

    final access = _decodeObject(response.body)['access']?.toString();
    if (access == null || access.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_refresh_response',
        message: 'The server returned an incomplete token-refresh response.',
      );
    }
    await _store.write(_accessKey, access);
    return access;
  }

  Future<String?> readAccessToken() => _store.read(_accessKey);

  Future<AuthUser?> readSavedUser() async {
    final raw = await _store.read(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final value = jsonDecode(raw);
      if (value is! Map) return null;
      return AuthUser.fromJson(Map<String, dynamic>.from(value));
    } on FormatException {
      return null;
    }
  }

  /// Headers for later customer endpoints protected by JWT access tokens.
  Future<Map<String, String>> authorizationHeaders() async {
    final token = await readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'not_authenticated',
        message: 'Please sign in before accessing this resource.',
      );
    }
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Returns the saved customer when a refresh token and user are stored.
  /// Never throws: any storage problem is treated as "no session".
  Future<AuthUser?> restoreSession() async {
    try {
      final refresh = await _store.read(_refreshKey);
      if (refresh == null || refresh.isEmpty) return null;
      final user = await readSavedUser();
      if (user == null || user.role.toUpperCase() != 'CUSTOMER') return null;
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Sends an authenticated JSON request. On HTTP 401 the access token is
  /// refreshed once (shared between concurrent callers) and the request retried.
  Future<http.Response> authorizedSend(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'not_authenticated',
        message: 'Please sign in before accessing this resource.',
      );
    }

    final first = await _sendWithToken(method, path, token, body);
    if (first.statusCode != 401) return first;

    // Another request may already have refreshed the token.
    final current = await readAccessToken();
    final fresh = (current != null && current.isNotEmpty && current != token)
        ? current
        : await _refreshOnce();
    return _sendWithToken(method, path, fresh, body);
  }

  Future<String> _refreshOnce() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight;
    final future = refreshAccessToken().whenComplete(() => _refreshing = null);
    _refreshing = future;
    return future;
  }

  Future<http.Response> _sendWithToken(
    String method,
    String path,
    String token,
    Map<String, dynamic>? body,
  ) async {
    final request = http.Request(method.toUpperCase(), ApiConfig.endpoint(path))
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        if (body != null) 'Content-Type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);
    try {
      final streamed =
          await _client.send(request).timeout(const Duration(seconds: 25));
      return await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        code: 'request_timeout',
        message: 'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Unable to reach the YalaFix server. Check your connection.',
      );
    }
  }

  /// Clears the local session; no server logout route was documented.
  Future<void> logout() => clearSession();

  Future<void> clearSession() async {
    await Future.wait([
      _store.delete(_accessKey),
      _store.delete(_refreshKey),
      _store.delete(_userKey),
    ]);
  }

  Future<void> _saveSession({
    required String accessToken,
    required String refreshToken,
    required AuthUser user,
  }) async {
    await Future.wait([
      _store.write(_accessKey, accessToken),
      _store.write(_refreshKey, refreshToken),
      _store.write(_userKey, jsonEncode(user.toJson())),
    ]);
  }

  Future<http.Response> _postJson(String path, Map<String, dynamic> body) async {
    try {
      return await _client.post(
        ApiConfig.endpoint(path),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        code: 'request_timeout',
        message: 'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Unable to reach the YalaFix server. Check your connection.',
      );
    }
  }

  ApiException _toApiException(http.Response response) {
    final decoded = _decodeObject(response.body);
    final errorValue = decoded['error'];
    final error = errorValue is Map
        ? Map<String, dynamic>.from(errorValue)
        : decoded;
    final code = error['code']?.toString() ?? 'http_${response.statusCode}';
    final message = error['message']?.toString() ??
        'The request could not be completed (HTTP ' +
            response.statusCode.toString() + ').';
    final detailsValue = error['details'];
    return ApiException(
      statusCode: response.statusCode,
      code: code,
      message: message,
      details: detailsValue is Map
          ? Map<String, dynamic>.from(detailsValue)
          : const {},
    );
  }

  Map<String, dynamic> _decodeObject(String body) {
    try {
      final value = jsonDecode(body);
      if (value is Map) return Map<String, dynamic>.from(value);
      return const {};
    } on FormatException {
      return const {};
    }
  }
}
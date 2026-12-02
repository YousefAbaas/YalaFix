import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Central API configuration for the YalaFix customer Flutter app.
class ApiConfig {
  static const String baseUrl = 'https://yalafix.147-45-79-108.sslip.io';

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

/// JWT authentication for verified, active customer accounts.
/// Admin credentials are never embedded in the mobile application.
class AuthApi {
  AuthApi._();
  static final AuthApi instance = AuthApi._();

  static const String _accessKey = 'yalafix.auth.access';
  static const String _refreshKey = 'yalafix.auth.refresh';
  static const String _userKey = 'yalafix.auth.user';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  final http.Client _client = http.Client();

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

  /// Restores a previously saved customer session without making a network
  /// request. Protected API calls can refresh the access token when needed.
  Future<AuthSession?> restoreSession() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    final user = await readSavedUser();

    final validSession = access != null &&
        access.isNotEmpty &&
        refresh != null &&
        refresh.isNotEmpty &&
        user != null &&
        user.id.isNotEmpty &&
        user.email.isNotEmpty &&
        user.role.toUpperCase() == 'CUSTOMER';

    if (!validSession) {
      await clearSession();
      return null;
    }

    return AuthSession(
      accessToken: access,
      refreshToken: refresh,
      user: user,
    );
  }

  /// Exchanges the saved refresh token for a new access token.
  /// Call this when a protected API request reports an expired access token.
  Future<String> refreshAccessToken() async {
    final refresh = await _storage.read(key: _refreshKey);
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
    await _storage.write(key: _accessKey, value: access);
    return access;
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<AuthUser?> readSavedUser() async {
    final raw = await _storage.read(key: _userKey);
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

  /// Clears the local session; no server logout route was documented.
  Future<void> logout() => clearSession();

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
      _storage.delete(key: _userKey),
    ]);
  }

  Future<void> _saveSession({
    required String accessToken,
    required String refreshToken,
    required AuthUser user,
  }) async {
    await Future.wait([
      _storage.write(key: _accessKey, value: accessToken),
      _storage.write(key: _refreshKey, value: refreshToken),
      _storage.write(key: _userKey, value: jsonEncode(user.toJson())),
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

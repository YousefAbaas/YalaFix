import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../security/secure_store.dart';
import '../security/validators.dart';

/// Backend location. Override per build:
/// `flutter run --dart-define=API_BASE_URL=https://api.example.com`
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://yalafix.147-45-79-108.sslip.io',
  );

  /// Validates and normalizes the backend base URL.
  /// HTTPS is mandatory in release builds and for every non-loopback host.
  static String resolveBaseUrl(
    String raw, {
    bool isRelease = const bool.fromEnvironment('dart.vm.product'),
  }) {
    final parsed = Uri.tryParse(raw.trim());
    if (parsed == null) {
      throw const FormatException('Invalid API base URL configuration.');
    }

    final scheme = parsed.scheme.toLowerCase();
    final host = parsed.host.toLowerCase();
    if (!parsed.hasScheme ||
        !parsed.hasAuthority ||
        !const {'http', 'https'}.contains(scheme) ||
        host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment) {
      throw const FormatException('Invalid API base URL configuration.');
    }

    // Uri.host excludes IPv6 brackets, so ::1 is recognized as loopback.
    final isLoopback =
        host == 'localhost' || host == '127.0.0.1' || host == '::1';
    if (scheme != 'https' && (isRelease || !isLoopback)) {
      throw const FormatException('API base URL must use HTTPS.');
    }

    final normalizedPath = parsed.path.replaceAll(RegExp(r'/+
}

/// Failure with a stable [code]; the UI maps codes to localized text, so
/// [message] is never shown to the user.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException($statusCode, $code)';
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.fullName = '',
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: (json['account_type'] ?? json['role'])?.toString() ?? '',
    fullName: (json['full_name'] ?? json['fullName'])?.toString() ?? '',
  );

  final String id;
  final String email;
  final String role;
  final String fullName;

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'role': role,
    'fullName': fullName,
  };
}

/// JWT authentication for customer accounts. Tokens live only in the
/// [SessionStore] (secure storage).
class AuthApi {
  AuthApi({required SessionStore session, http.Client? client})
    : _session = session,
      _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 25);
  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  final SessionStore _session;
  final http.Client _client;
  Future<String>? _refreshing;
  int? _refreshingGeneration;
  int _sessionGeneration = 0;
  void Function()? _onSessionCleared;

  /// Called when a rejected refresh token forces local sign-out.
  void setSessionClearedListener(void Function()? listener) {
    _onSessionCleared = listener;
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint('/api/v1/auth/login'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': normalizeEmail(email), 'password': password}),
      ),
    );
    if (response.statusCode != 200) throw _toException(response);

    final dataValue = _decode(response.body)['data'];
    final data = dataValue is Map<String, dynamic> ? dataValue : const <String, dynamic>{};
    final access = data['access_token']?.toString() ?? '';
    final refresh = data['refresh_token']?.toString() ?? '';
    final userValue = data['user'];
    if (access.isEmpty || refresh.isEmpty || userValue is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_auth_response',
        message: 'Incomplete authentication response.',
      );
    }
    final user = AuthUser.fromJson(userValue);
    if (user.id.isEmpty || user.email.isEmpty || user.role.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_user_response',
        message: 'Incomplete user information.',
      );
    }
    // This is the customer app; technician accounts use a separate app.
    if (user.role.toUpperCase() != 'CUSTOMER') {
      throw const ApiException(
        statusCode: 403,
        code: 'unsupported_role',
        message: 'Customer accounts only.',
      );
    }
    _sessionGeneration++;
    await _session.save(access: access, refresh: refresh);
    await _session.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  /// The saved customer, or null. Never throws: a storage problem simply
  /// means "not signed in".
  Future<AuthUser?> restoreSession() async {
    try {
      final refresh = await _session.refreshToken;
      if (refresh == null || refresh.isEmpty) return null;
      final raw = await _session.userJson;
      if (raw == null || raw.isEmpty) return null;
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) return null;
      final user = AuthUser.fromJson(value);
      if (user.id.isEmpty || user.email.isEmpty) return null;
      return user.role.toUpperCase() == 'CUSTOMER' ? user : null;
    } catch (_) {
      return null;
    }
  }

  /// Authenticated JSON request. On HTTP 401 (or a missing access token while
  /// a refresh token is still stored) the access token is refreshed once
  /// (shared between concurrent callers) and the request is retried.
  Future<http.Response> authorizedSend(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    // Bind this request to the account that was active when it started. A
    // late 401 must never be retried with a token from a newly signed-in user.
    final generation = _sessionGeneration;

    void ensureSessionIsCurrent() {
      if (generation != _sessionGeneration) {
        throw const ApiException(
          statusCode: 401,
          code: 'not_authenticated',
          message: 'Session changed.',
        );
      }
    }

    var token = await _session.accessToken;
    ensureSessionIsCurrent();
    if (token == null || token.isEmpty) {
      final refresh = await _session.refreshToken;
      ensureSessionIsCurrent();
      if (refresh == null || refresh.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          code: 'not_authenticated',
          message: 'Sign in required.',
        );
      }
      token = await _refreshOnce();
      ensureSessionIsCurrent();
    }

    final first = await _sendWithToken(method, path, token, body);
    ensureSessionIsCurrent();
    if (first.statusCode != 401) return first;

    // Reuse a freshly rotated token only if the session generation is intact.
    final current = await _session.accessToken;
    ensureSessionIsCurrent();
    final fresh = (current != null && current.isNotEmpty && current != token)
        ? current
        : await _refreshOnce();
    ensureSessionIsCurrent();

    final retried = await _sendWithToken(method, path, fresh, body);
    ensureSessionIsCurrent();
    return retried;
  }

  /// Releases the underlying HTTP client when no longer needed.
  void close() => _client.close();

  /// Current profile from the server; also refreshes the saved copy.
  /// Returns null when the response carries no profile.
  Future<AuthUser?> fetchProfile() async {
    final response = await authorizedSend('GET', '/api/v1/auth/me');
    if (response.statusCode != 200) throw _toException(response);
    final data = _decode(response.body)['data'];
    if (data is! Map<String, dynamic> || data['email'] == null) return null;
    final user = AuthUser.fromJson(data);
    if (user.id.isEmpty || user.role.toUpperCase() != 'CUSTOMER') return null;
    await _session.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await authorizedSend(
      'POST',
      '/api/v1/auth/password/change',
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
    if (response.statusCode != 200) throw _toException(response);
  }

  /// Revokes every session of this account on the server, then clears the
  /// local one.
  Future<void> logoutAll() async {
    final response = await authorizedSend('POST', '/api/v1/auth/logout-all');
    if (response.statusCode != 200) throw _toException(response);
    await _session.signOut();
  }

  /// Registers a customer account; the server emails a 6-digit code.
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String password,
  }) => _post('/api/v1/auth/register/customer', {
    'email': normalizeEmail(email),
    'password': password,
    'full_name': fullName.trim(),
  }, expect: 201);

  Future<void> requestEmailVerification(String email) => _post(
    '/api/v1/auth/email/verification/request',
    {'email': normalizeEmail(email)},
  );

  Future<void> confirmEmailVerification({
    required String email,
    required String code,
  }) => _post('/api/v1/auth/email/verification/confirm', {
    'email': normalizeEmail(email),
    'code': code,
  });

  /// Always answers generically, so it never reveals whether the e-mail exists.
  Future<void> requestPasswordReset(String email) => _post(
    '/api/v1/auth/password/forgot',
    {'email': normalizeEmail(email)},
  );

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _post('/api/v1/auth/password/reset', {
    'email': normalizeEmail(email),
    'code': code,
    'new_password': newPassword,
  });

  Future<void> _post(
    String path,
    Map<String, Object?> body, {
    int expect = 200,
  }) async {
    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint(path),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
    );
    if (response.statusCode != expect) throw _toException(response);
  }

  /// Revokes the refresh session on the server when reachable, and always
  /// clears the local session so sign-out never waits on the network.
  Future<void> logout() async {
    final refresh = await _session.refreshToken;
    _sessionGeneration++;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _guard(
          () => _client.post(
            ApiConfig.endpoint('/api/v1/auth/logout'),
            headers: _jsonHeaders,
            body: jsonEncode({'refresh_token': refresh}),
          ),
        ).timeout(const Duration(seconds: 3));
      } on ApiException {
        // Offline or rejected: the local sign-out below still happens.
      } on TimeoutException {
        // Same: do not keep the user waiting.
      }
    }
    await _session.signOut();
  }

  Future<String> _refreshOnce() {
    final generation = _sessionGeneration;
    final inFlight = _refreshing;
    if (inFlight != null && _refreshingGeneration == generation) {
      return inFlight;
    }

    late final Future<String> future;
    future = _refreshAccessToken().whenComplete(() {
      if (identical(_refreshing, future)) {
        _refreshing = null;
        _refreshingGeneration = null;
      }
    });
    _refreshing = future;
    _refreshingGeneration = generation;
    return future;
  }

  Future<String> _refreshAccessToken() async {
    final generation = _sessionGeneration;
    final refresh = await _session.refreshToken;
    if (generation != _sessionGeneration) {
      throw const ApiException(
        statusCode: 401,
        code: 'not_authenticated',
        message: 'Session changed.',
      );
    }
    if (refresh == null || refresh.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'missing_refresh_token',
        message: 'No saved session.',
      );
    }

    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint('/api/v1/auth/refresh'),
        headers: _jsonHeaders,
        body: jsonEncode({'refresh_token': refresh}),
      ),
    );
    if (response.statusCode != 200) {
      final error = _toException(response);
      if (const {401, 403}.contains(response.statusCode) &&
          generation == _sessionGeneration) {
        _sessionGeneration++;
        await _session.signOut();
        _onSessionCleared?.call();
      }
      throw error;
    }

    final dataValue = _decode(response.body)['data'];
    final data = dataValue is Map<String, dynamic>
        ? dataValue
        : const <String, dynamic>{};
    final access = data['access_token']?.toString() ?? '';
    if (access.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_refresh_response',
        message: 'Incomplete refresh response.',
      );
    }
    if (generation != _sessionGeneration) {
      throw const ApiException(
        statusCode: 401,
        code: 'not_authenticated',
        message: 'Session changed.',
      );
    }

    // The server rotates refresh tokens; keep the new one or the next
    // refresh would be rejected.
    final rotated = data['refresh_token']?.toString() ?? '';
    await _session.save(
      access: access,
      refresh: rotated.isEmpty ? refresh : rotated,
    );
    return access;
  }

  Future<http.Response> _sendWithToken(
    String method,
    String path,
    String token,
    Map<String, dynamic>? body,
  ) {
    return _guard(() async {
      final request = http.Request(method.toUpperCase(), ApiConfig.endpoint(path))
        ..headers.addAll({
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          if (body != null) 'Content-Type': 'application/json',
        });
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  Future<http.Response> _guard(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        code: 'request_timeout',
        message: 'Request timed out.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Network unreachable.',
      );
    }
  }

  ApiException _toException(http.Response response) {
    final decoded = _decode(response.body);
    final errorValue = decoded['error'];
    final error = errorValue is Map<String, dynamic> ? errorValue : decoded;
    return ApiException(
      statusCode: response.statusCode,
      code:
          error['code']?.toString().toLowerCase() ??
          'http_${response.statusCode}',
      message: error['message']?.toString() ?? 'HTTP ${response.statusCode}',
    );
  }

  Map<String, dynamic> _decode(String body) {
    try {
      final value = jsonDecode(body);
      return value is Map<String, dynamic> ? value : const {};
    } on FormatException {
      return const {};
    }
  }
}
), '');
    return parsed.replace(scheme: scheme, path: normalizedPath).toString();
  }

  static Uri endpoint(String path) {
    final base = resolveBaseUrl(baseUrl);
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalizedPath');
  }
}

/// Failure with a stable [code]; the UI maps codes to localized text, so
/// [message] is never shown to the user.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException($statusCode, $code)';
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.fullName = '',
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: (json['account_type'] ?? json['role'])?.toString() ?? '',
    fullName: (json['full_name'] ?? json['fullName'])?.toString() ?? '',
  );

  final String id;
  final String email;
  final String role;
  final String fullName;

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'role': role,
    'fullName': fullName,
  };
}

/// JWT authentication for customer accounts. Tokens live only in the
/// [SessionStore] (secure storage).
class AuthApi {
  AuthApi({required SessionStore session, http.Client? client})
    : _session = session,
      _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 25);
  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  final SessionStore _session;
  final http.Client _client;
  Future<String>? _refreshing;

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint('/api/v1/auth/login'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': normalizeEmail(email), 'password': password}),
      ),
    );
    if (response.statusCode != 200) throw _toException(response);

    final dataValue = _decode(response.body)['data'];
    final data = dataValue is Map<String, dynamic> ? dataValue : const <String, dynamic>{};
    final access = data['access_token']?.toString() ?? '';
    final refresh = data['refresh_token']?.toString() ?? '';
    final userValue = data['user'];
    if (access.isEmpty || refresh.isEmpty || userValue is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_auth_response',
        message: 'Incomplete authentication response.',
      );
    }
    final user = AuthUser.fromJson(userValue);
    if (user.id.isEmpty || user.email.isEmpty || user.role.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_user_response',
        message: 'Incomplete user information.',
      );
    }
    // This is the customer app; technician accounts use a separate app.
    if (user.role.toUpperCase() != 'CUSTOMER') {
      throw const ApiException(
        statusCode: 403,
        code: 'unsupported_role',
        message: 'Customer accounts only.',
      );
    }
    await _session.save(access: access, refresh: refresh);
    await _session.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  /// The saved customer, or null. Never throws: a storage problem simply
  /// means "not signed in".
  Future<AuthUser?> restoreSession() async {
    try {
      final refresh = await _session.refreshToken;
      if (refresh == null || refresh.isEmpty) return null;
      final raw = await _session.userJson;
      if (raw == null || raw.isEmpty) return null;
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) return null;
      final user = AuthUser.fromJson(value);
      if (user.id.isEmpty || user.email.isEmpty) return null;
      return user.role.toUpperCase() == 'CUSTOMER' ? user : null;
    } catch (_) {
      return null;
    }
  }

  /// Authenticated JSON request. On HTTP 401 (or a missing access token while
  /// a refresh token is still stored) the access token is refreshed once
  /// (shared between concurrent callers) and the request is retried.
  Future<http.Response> authorizedSend(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    var token = await _session.accessToken;
    if (token == null || token.isEmpty) {
      final refresh = await _session.refreshToken;
      if (refresh == null || refresh.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          code: 'not_authenticated',
          message: 'Sign in required.',
        );
      }
      token = await _refreshOnce();
    }
    final first = await _sendWithToken(method, path, token, body);
    if (first.statusCode != 401) return first;

    // Another request may already have refreshed the token.
    final current = await _session.accessToken;
    final fresh = (current != null && current.isNotEmpty && current != token)
        ? current
        : await _refreshOnce();
    return _sendWithToken(method, path, fresh, body);
  }

  /// Releases the underlying HTTP client when no longer needed.
  void close() => _client.close();

  /// Current profile from the server; also refreshes the saved copy.
  /// Returns null when the response carries no profile.
  Future<AuthUser?> fetchProfile() async {
    final response = await authorizedSend('GET', '/api/v1/auth/me');
    if (response.statusCode != 200) throw _toException(response);
    final data = _decode(response.body)['data'];
    if (data is! Map<String, dynamic> || data['email'] == null) return null;
    final user = AuthUser.fromJson(data);
    if (user.id.isEmpty || user.role.toUpperCase() != 'CUSTOMER') return null;
    await _session.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await authorizedSend(
      'POST',
      '/api/v1/auth/password/change',
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
    if (response.statusCode != 200) throw _toException(response);
  }

  /// Revokes every session of this account on the server, then clears the
  /// local one.
  Future<void> logoutAll() async {
    final response = await authorizedSend('POST', '/api/v1/auth/logout-all');
    if (response.statusCode != 200) throw _toException(response);
    await _session.signOut();
  }

  /// Registers a customer account; the server emails a 6-digit code.
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String password,
  }) => _post('/api/v1/auth/register/customer', {
    'email': normalizeEmail(email),
    'password': password,
    'full_name': fullName.trim(),
  }, expect: 201);

  Future<void> requestEmailVerification(String email) => _post(
    '/api/v1/auth/email/verification/request',
    {'email': normalizeEmail(email)},
  );

  Future<void> confirmEmailVerification({
    required String email,
    required String code,
  }) => _post('/api/v1/auth/email/verification/confirm', {
    'email': normalizeEmail(email),
    'code': code,
  });

  /// Always answers generically, so it never reveals whether the e-mail exists.
  Future<void> requestPasswordReset(String email) => _post(
    '/api/v1/auth/password/forgot',
    {'email': normalizeEmail(email)},
  );

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _post('/api/v1/auth/password/reset', {
    'email': normalizeEmail(email),
    'code': code,
    'new_password': newPassword,
  });

  Future<void> _post(
    String path,
    Map<String, Object?> body, {
    int expect = 200,
  }) async {
    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint(path),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
    );
    if (response.statusCode != expect) throw _toException(response);
  }

  /// Revokes the refresh session on the server when reachable, and always
  /// clears the local session so sign-out never waits on the network.
  Future<void> logout() async {
    final refresh = await _session.refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _guard(
          () => _client.post(
            ApiConfig.endpoint('/api/v1/auth/logout'),
            headers: _jsonHeaders,
            body: jsonEncode({'refresh_token': refresh}),
          ),
        ).timeout(const Duration(seconds: 3));
      } on ApiException {
        // Offline or rejected: the local sign-out below still happens.
      } on TimeoutException {
        // Same: do not keep the user waiting.
      }
    }
    await _session.signOut();
  }

  Future<String> _refreshOnce() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight;
    final future = _refreshAccessToken().whenComplete(() => _refreshing = null);
    _refreshing = future;
    return future;
  }

  Future<String> _refreshAccessToken() async {
    final refresh = await _session.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'missing_refresh_token',
        message: 'No saved session.',
      );
    }
    final response = await _guard(
      () => _client.post(
        ApiConfig.endpoint('/api/v1/auth/refresh'),
        headers: _jsonHeaders,
        body: jsonEncode({'refresh_token': refresh}),
      ),
    );
    if (response.statusCode != 200) {
      final error = _toException(response);
      if (const {401, 403}.contains(response.statusCode)) {
        await _session.signOut();
      }
      throw error;
    }
    final dataValue = _decode(response.body)['data'];
    final data = dataValue is Map<String, dynamic> ? dataValue : const <String, dynamic>{};
    final access = data['access_token']?.toString() ?? '';
    if (access.isEmpty) {
      throw const ApiException(
        statusCode: 502,
        code: 'invalid_refresh_response',
        message: 'Incomplete refresh response.',
      );
    }
    // The server rotates refresh tokens: keep the new one or the next
    // refresh would be rejected.
    final rotated = data['refresh_token']?.toString() ?? '';
    await _session.save(access: access, refresh: rotated.isEmpty ? refresh : rotated);
    return access;
  }

  Future<http.Response> _sendWithToken(
    String method,
    String path,
    String token,
    Map<String, dynamic>? body,
  ) {
    return _guard(() async {
      final request = http.Request(method.toUpperCase(), ApiConfig.endpoint(path))
        ..headers.addAll({
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          if (body != null) 'Content-Type': 'application/json',
        });
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  Future<http.Response> _guard(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        code: 'request_timeout',
        message: 'Request timed out.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Network unreachable.',
      );
    }
  }

  ApiException _toException(http.Response response) {
    final decoded = _decode(response.body);
    final errorValue = decoded['error'];
    final error = errorValue is Map<String, dynamic> ? errorValue : decoded;
    return ApiException(
      statusCode: response.statusCode,
      code:
          error['code']?.toString().toLowerCase() ??
          'http_${response.statusCode}',
      message: error['message']?.toString() ?? 'HTTP ${response.statusCode}',
    );
  }

  Map<String, dynamic> _decode(String body) {
    try {
      final value = jsonDecode(body);
      return value is Map<String, dynamic> ? value : const {};
    } on FormatException {
      return const {};
    }
  }
}

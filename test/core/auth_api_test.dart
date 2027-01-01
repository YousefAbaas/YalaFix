import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, dynamic> _loginBody({String access = 'old', String role = 'CUSTOMER'}) => {
  'success': true,
  'data': {
    'access_token': access,
    'token_type': 'Bearer',
    'expires_in': 900,
    'refresh_token': 'refresh-1',
    'user': {
      'id': 'u1',
      'email': 'c@example.com',
      'full_name': 'Test Customer',
      'account_type': role,
      'status': 'ACTIVE',
      'is_email_verified': true,
    },
  },
  'meta': {'request_id': 'r1'},
};

Map<String, dynamic> _refreshBody(String access, [String? refresh]) => {
  'success': true,
  'data': {
    'access_token': access,
    'token_type': 'Bearer',
    if (refresh != null) 'refresh_token': refresh,
  },
};

AuthApi _api(MockClientHandler handler, [SessionStore? session]) => AuthApi(
  session: session ?? SessionStore(MemorySecureStore()),
  client: MockClient(handler),
);

void main() {
  test('login stores tokens and the customer profile', () async {
    final session = SessionStore(MemorySecureStore());
    final api = _api((_) async => _json(_loginBody()), session);

    final user = await api.login(email: ' c@example.com ', password: 'secret');

    expect(user.email, 'c@example.com');
    expect(await session.accessToken, 'old');
    expect(await session.refreshToken, 'refresh-1');
    expect((await api.restoreSession())?.id, 'u1');
  });

  test('login sends the trimmed email and password as JSON', () async {
    late http.Request seen;
    final api = _api((request) async {
      seen = request;
      return _json(_loginBody());
    });

    await api.login(email: ' c@example.com ', password: 'secret');

    expect(seen.url.path, endsWith('/api/v1/auth/login'));
    expect(jsonDecode(seen.body), {'email': 'c@example.com', 'password': 'secret'});
  });

  test('wrong credentials surface a stable error code', () async {
    final api = _api(
      (_) async => _json({
        'error': {'code': 'invalid_credentials', 'message': 'no'},
      }, 401),
    );
    await expectLater(
      api.login(email: 'c@example.com', password: 'bad'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.code, 'code', 'invalid_credentials'),
      ),
    );
  });

  test('technician accounts are rejected and nothing is saved', () async {
    final session = SessionStore(MemorySecureStore());
    final api = _api((_) async => _json(_loginBody(role: 'TECHNICIAN')), session);

    await expectLater(
      api.login(email: 't@example.com', password: 'x'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'unsupported_role')),
    );
    expect(await session.isSignedIn, isFalse);
  });

  test('network failure maps to network_error', () async {
    final api = _api((_) async => throw http.ClientException('offline'));
    await expectLater(
      api.login(email: 'c@example.com', password: 'x'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network_error')),
    );
  });

  test('restoreSession is null without a session and after logout', () async {
    final api = _api((_) async => _json(_loginBody()));
    expect(await api.restoreSession(), isNull);

    await api.login(email: 'c@example.com', password: 'secret');
    expect(await api.restoreSession(), isNotNull);

    await api.logout();
    expect(await api.restoreSession(), isNull);
  });

  test('authorizedSend refreshes once on 401 and retries', () async {
    var refreshCalls = 0;
    final seenAuth = <String>[];
    final api = _api((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/login')) return _json(_loginBody());
      if (path.endsWith('/auth/refresh')) {
        refreshCalls++;
        return _json(_refreshBody('new', 'refresh-2'));
      }
      seenAuth.add(request.headers['Authorization'] ?? '');
      return request.headers['Authorization'] == 'Bearer new'
          ? _json({'ok': true})
          : _json({'detail': 'expired'}, 401);
    });
    await api.login(email: 'c@example.com', password: 'secret');

    final response = await api.authorizedSend('GET', '/api/v1/me/');

    expect(response.statusCode, 200);
    expect(refreshCalls, 1);
    expect(seenAuth, ['Bearer old', 'Bearer new']);
  });

  test('concurrent 401 responses share one refresh request', () async {
    var refreshCalls = 0;
    final api = _api((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/login')) return _json(_loginBody());
      if (path.endsWith('/auth/refresh')) {
        refreshCalls++;
        return _json(_refreshBody('new', 'refresh-2'));
      }
      return request.headers['Authorization'] == 'Bearer new'
          ? _json({'ok': true})
          : _json({'detail': 'expired'}, 401);
    });
    await api.login(email: 'c@example.com', password: 'secret');

    final results = await Future.wait([
      api.authorizedSend('GET', '/api/v1/a/'),
      api.authorizedSend('GET', '/api/v1/b/'),
      api.authorizedSend('GET', '/api/v1/c/'),
    ]);

    expect(results.map((r) => r.statusCode).toList(), [200, 200, 200]);
    expect(refreshCalls, 1);
  });

  test('refresh sends refresh_token and stores the rotated one', () async {
    final session = SessionStore(MemorySecureStore());
    final bodies = <Map<String, dynamic>>[];
    final api = _api((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/login')) return _json(_loginBody());
      if (path.endsWith('/auth/refresh')) {
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return _json(_refreshBody('new-${bodies.length}', 'refresh-${bodies.length + 1}'));
      }
      return request.headers['Authorization'] == 'Bearer new-2'
          ? _json({'ok': true})
          : _json({'detail': 'expired'}, 401);
    }, session);
    await api.login(email: 'c@example.com', password: 'secret');

    final response = await api.authorizedSend('GET', '/api/v1/me/');
    expect(response.statusCode, 401, reason: 'new-1 is still not accepted');
    final second = await api.authorizedSend('GET', '/api/v1/me/');

    expect(second.statusCode, 200);
    expect(bodies, [
      {'refresh_token': 'refresh-1'},
      {'refresh_token': 'refresh-2'},
    ]);
    expect(await session.refreshToken, 'refresh-3');
  });

  test('logout revokes the session on the server and signs out', () async {
    final session = SessionStore(MemorySecureStore());
    http.Request? logoutRequest;
    final api = _api((request) async {
      if (request.url.path.endsWith('/auth/logout')) {
        logoutRequest = request;
        return _json({'success': true});
      }
      return _json(_loginBody());
    }, session);
    await api.login(email: 'c@example.com', password: 'secret');

    await api.logout();

    expect(jsonDecode(logoutRequest!.body), {'refresh_token': 'refresh-1'});
    expect(await session.isSignedIn, isFalse);
  });

  test('logout still signs out when the server is unreachable', () async {
    final session = SessionStore(MemorySecureStore());
    final api = _api((request) async {
      if (request.url.path.endsWith('/auth/logout')) {
        throw http.ClientException('offline');
      }
      return _json(_loginBody());
    }, session);
    await api.login(email: 'c@example.com', password: 'secret');

    await api.logout();

    expect(await session.isSignedIn, isFalse);
  });

  test('a rejected refresh token signs the user out', () async {
    final session = SessionStore(MemorySecureStore());
    final api = _api((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/login')) return _json(_loginBody());
      return _json({'detail': 'invalid'}, 401);
    }, session);
    await api.login(email: 'c@example.com', password: 'secret');

    await expectLater(
      api.authorizedSend('GET', '/api/v1/me/'),
      throwsA(isA<ApiException>()),
    );
    expect(await session.isSignedIn, isFalse);
    expect(await api.restoreSession(), isNull);
  });

  test('authorizedSend without a session throws not_authenticated', () async {
    final api = _api((_) async => _json({}));
    await expectLater(
      api.authorizedSend('GET', '/api/v1/me/'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'not_authenticated')),
    );
  });

  test('unverified email (403) keeps the documented error code', () async {
    final api = _api(
      (_) async => _json({
        'success': false,
        'error': {
          'code': 'email_not_verified',
          'message': 'Please verify your email address before logging in.',
        },
      }, 403),
    );
    await expectLater(
      api.login(email: 'c@example.com', password: 'secret'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 403)
            .having((e) => e.code, 'code', 'email_not_verified'),
      ),
    );
  });

  test('locked account (423) is reported with its status', () async {
    final api = _api(
      (_) async => _json({
        'success': false,
        'error': {'code': 'account_locked', 'message': 'Locked'},
      }, 423),
    );
    await expectLater(
      api.login(email: 'c@example.com', password: 'secret'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 423)),
    );
  });

  test('registerCustomer posts the documented body and accepts 201', () async {
    http.Request? seen;
    final api = _api((request) async {
      seen = request;
      return _json({'success': true}, 201);
    }, SessionStore(MemorySecureStore()));

    await api.registerCustomer(
      fullName: ' Test User ',
      email: ' c@example.com ',
      password: 'longenough1',
    );

    expect(seen!.url.path, endsWith('/api/v1/auth/register/customer'));
    expect(jsonDecode(seen!.body), {
      'email': 'c@example.com',
      'password': 'longenough1',
      'full_name': 'Test User',
    });
  });

  test('verification and password reset use the documented endpoints', () async {
    final calls = <String, Object?>{};
    final api = _api((request) async {
      calls[request.url.path] = jsonDecode(request.body);
      return _json({'success': true});
    }, SessionStore(MemorySecureStore()));

    await api.requestEmailVerification('c@example.com');
    await api.confirmEmailVerification(email: 'c@example.com', code: '123456');
    await api.requestPasswordReset('c@example.com');
    await api.resetPassword(
      email: 'c@example.com',
      code: '654321',
      newPassword: 'longenough1',
    );

    expect(calls.keys.map((p) => p.replaceAll('/api/v1/auth/', '')), [
      'email/verification/request',
      'email/verification/confirm',
      'password/forgot',
      'password/reset',
    ]);
    expect(calls['/api/v1/auth/password/reset'], {
      'email': 'c@example.com',
      'code': '654321',
      'new_password': 'longenough1',
    });
  });

  test('server error codes are lower-cased and keep the status', () async {
    final api = _api(
      (request) async => _json({
        'success': false,
        'error': {'code': 'EMAIL_NOT_VERIFIED', 'message': 'x'},
      }, 403),
      SessionStore(MemorySecureStore()),
    );

    await expectLater(
      api.login(email: 'c@example.com', password: 'secret'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'email_not_verified')
            .having((e) => e.statusCode, 'status', 403),
      ),
    );
  });

  test('registering an existing e-mail surfaces the 409 code', () async {
    final api = _api(
      (request) async => _json({
        'success': false,
        'error': {'code': 'EMAIL_ALREADY_REGISTERED', 'message': 'x'},
      }, 409),
      SessionStore(MemorySecureStore()),
    );

    await expectLater(
      api.registerCustomer(
        fullName: 'Test User',
        email: 'c@example.com',
        password: 'longenough1',
      ),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'email_already_registered'),
      ),
    );
  });

  test('the full name from the API is kept with the saved session', () async {
    final session = SessionStore(MemorySecureStore());
    final api = _api((_) async => _json(_loginBody()), session);

    final user = await api.login(email: 'c@example.com', password: 'secret');

    expect(user.fullName, 'Test Customer');
    expect((await api.restoreSession())?.fullName, 'Test Customer');
  });

  group('signed-in account calls', () {
    late SessionStore session;
    late List<String> calls;
    late AuthApi api;

    setUp(() async {
      session = SessionStore(MemorySecureStore());
      calls = [];
      api = _api((request) async {
        calls.add('${request.method} ${request.url.path}');
        final path = request.url.path;
        if (path.endsWith('/auth/login')) return _json(_loginBody());
        if (path.endsWith('/auth/refresh')) {
          return _json(_refreshBody('new-token', 'refresh-2'));
        }
        if (path.endsWith('/auth/me')) {
          return _json({
            'success': true,
            'data': {
              'id': 'u1',
              'email': 'c@example.com',
              'full_name': 'New Name',
              'account_type': 'CUSTOMER',
            },
          });
        }
        if (path.endsWith('/password/change')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return body['current_password'] == 'right'
              ? _json({'success': true})
              : _json({
                  'success': false,
                  'error': {'code': 'INVALID_CREDENTIALS', 'message': 'x'},
                }, 401);
        }
        return _json({'success': true});
      }, session);
      await api.login(email: 'c@example.com', password: 'secret');
    });

    test('fetchProfile updates the saved user', () async {
      final user = await api.fetchProfile();
      expect(user?.fullName, 'New Name');
      expect((await api.restoreSession())?.fullName, 'New Name');
    });

    test('changePassword succeeds with the right current password', () async {
      await api.changePassword(
        currentPassword: 'right',
        newPassword: 'longenough1',
      );
      expect(calls, contains('POST /api/v1/auth/password/change'));
    });

    test('a wrong current password is reported as a 401', () async {
      await expectLater(
        api.changePassword(currentPassword: 'wrong', newPassword: 'longenough1'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', 401),
        ),
      );
    });

    test('logoutAll calls the server and clears the session', () async {
      await api.logoutAll();
      expect(calls, contains('POST /api/v1/auth/logout-all'));
      expect(await session.isSignedIn, isFalse);
    });
  });

  group('auth lifecycle hardening', () {
    test('API URL validation rejects unsupported schemes and preserves IPv6', () {
      expect(
        ApiConfig.resolveBaseUrl('https://api.yalafix.app///', isRelease: true),
        'https://api.yalafix.app',
      );
      expect(
        ApiConfig.resolveBaseUrl('http://localhost:8000/', isRelease: false),
        'http://localhost:8000',
      );
      expect(
        ApiConfig.resolveBaseUrl('http://[::1]:8000///', isRelease: false),
        'http://[::1]:8000',
      );
      expect(
        ApiConfig.resolveBaseUrl('http://[::1]:8000/api///', isRelease: false),
        'http://[::1]:8000/api',
      );
      expect(
        () => ApiConfig.resolveBaseUrl('http://api.yalafix.app', isRelease: false),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => ApiConfig.resolveBaseUrl('http://localhost:8000', isRelease: true),
        throwsA(isA<FormatException>()),
      );

      for (final unsupported in [
        'ftp://localhost:8000',
        'file:///tmp/yalafix-api',
        'javascript:alert(1)',
      ]) {
        expect(
          () => ApiConfig.resolveBaseUrl(unsupported, isRelease: false),
          throwsA(isA<FormatException>()),
          reason: 'Unsupported URL scheme must be rejected: $unsupported',
        );
      }
    });

    test('a stale 401 request is never retried with another account token', () async {
      final session = SessionStore(MemorySecureStore());
      await session.save(
        access: 'account-a-access',
        refresh: 'account-a-refresh',
      );
      final requestStarted = Completer<void>();
      final releaseFirstResponse = Completer<void>();
      var protectedCalls = 0;
      var refreshCalls = 0;
      final seenAuth = <String>[];

      final api = _api((request) async {
        final path = request.url.path;
        if (path.endsWith('/auth/login')) {
          return _json(_loginBody(access: 'account-b-access'));
        }
        if (path.endsWith('/auth/refresh')) {
          refreshCalls++;
          return _json(
            _refreshBody('account-b-refreshed', 'account-b-refresh-2'),
          );
        }

        protectedCalls++;
        seenAuth.add(request.headers['Authorization'] ?? '');
        if (protectedCalls == 1) {
          requestStarted.complete();
          await releaseFirstResponse.future;
          return _json({'error': {'code': 'token_expired'}}, 401);
        }
        return _json({'ok': true});
      }, session);

      final pending = api.authorizedSend('GET', '/api/v1/private');
      await requestStarted.future;

      // A second account signs in while the first account's request is in flight.
      await api.login(email: 'b@example.com', password: 'secret');
      releaseFirstResponse.complete();

      await expectLater(
        pending,
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'not_authenticated',
          ),
        ),
      );
      expect(protectedCalls, 1);
      expect(seenAuth, ['Bearer account-a-access']);
      expect(refreshCalls, 0);
      expect(await session.accessToken, 'account-b-access');
    });
  });

}

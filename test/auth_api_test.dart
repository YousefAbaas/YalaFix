import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/services/auth_api.dart';

void main() {
  group('ApiConfig', () {
    test('builds the documented login endpoint', () {
      expect(
        ApiConfig.endpoint('/api/v1/auth/login/').toString(),
        'https://yalafix.147-45-79-108.sslip.io/api/v1/auth/login/',
      );
    });

    test('builds the documented refresh endpoint', () {
      expect(
        ApiConfig.endpoint('api/v1/auth/token/refresh/').toString(),
        'https://yalafix.147-45-79-108.sslip.io/api/v1/auth/token/refresh/',
      );
    });
  });

  group('AuthUser', () {
    test('parses the customer payload returned by the login schema', () {
      final user = AuthUser.fromJson({
        'id': '3fa85f64-5717-4562-b3fc-2c963f66afa6',
        'email': 'customer@example.com',
        'role': 'CUSTOMER',
      });

      expect(user.id, '3fa85f64-5717-4562-b3fc-2c963f66afa6');
      expect(user.email, 'customer@example.com');
      expect(user.role, 'CUSTOMER');
      expect(user.toJson()['email'], 'customer@example.com');
    });
  });

  group('AuthApi session handling', () {
    http.Response json(Object body, [int status = 200]) => http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
        );

    Map<String, dynamic> loginBody({String access = 'old'}) => {
          'access': access,
          'refresh': 'refresh-1',
          'user': {'id': 'u1', 'email': 'c@example.com', 'role': 'CUSTOMER'},
        };

    test('restoreSession returns null without saved tokens', () async {
      final api = AuthApi.custom(
        client: MockClient((_) async => json({})),
        store: MemoryTokenStore(),
      );
      expect(await api.restoreSession(), isNull);
    });

    test('restoreSession returns the customer saved by login', () async {
      final api = AuthApi.custom(
        client: MockClient((_) async => json(loginBody())),
        store: MemoryTokenStore(),
      );
      await api.login(email: 'c@example.com', password: 'secret');
      final user = await api.restoreSession();
      expect(user?.email, 'c@example.com');
      await api.logout();
      expect(await api.restoreSession(), isNull);
    });

    test('rejects non-customer accounts', () async {
      final api = AuthApi.custom(
        client: MockClient((_) async => json({
              'access': 'a',
              'refresh': 'r',
              'user': {'id': 'u2', 'email': 't@example.com', 'role': 'TECHNICIAN'},
            })),
        store: MemoryTokenStore(),
      );
      expect(
        () => api.login(email: 't@example.com', password: 'x'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'unsupported_role')),
      );
    });

    test('authorizedSend refreshes once on 401 and retries', () async {
      var refreshCalls = 0;
      final seenAuth = <String>[];
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/auth/login/')) return json(loginBody());
        if (path.endsWith('/auth/token/refresh/')) {
          refreshCalls++;
          return json({'access': 'new'});
        }
        seenAuth.add(request.headers['Authorization'] ?? '');
        return request.headers['Authorization'] == 'Bearer new'
            ? json({'ok': true})
            : json({'detail': 'expired'}, 401);
      });
      final api = AuthApi.custom(client: client, store: MemoryTokenStore());
      await api.login(email: 'c@example.com', password: 'secret');

      final response = await api.authorizedSend('GET', '/api/v1/me/');

      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
      expect(seenAuth, ['Bearer old', 'Bearer new']);
    });

    test('concurrent 401 responses share a single refresh request', () async {
      var refreshCalls = 0;
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/auth/login/')) return json(loginBody());
        if (path.endsWith('/auth/token/refresh/')) {
          refreshCalls++;
          return json({'access': 'new'});
        }
        return request.headers['Authorization'] == 'Bearer new'
            ? json({'ok': true})
            : json({'detail': 'expired'}, 401);
      });
      final api = AuthApi.custom(client: client, store: MemoryTokenStore());
      await api.login(email: 'c@example.com', password: 'secret');

      final results = await Future.wait([
        api.authorizedSend('GET', '/api/v1/a/'),
        api.authorizedSend('GET', '/api/v1/b/'),
        api.authorizedSend('GET', '/api/v1/c/'),
      ]);

      expect(results.map((r) => r.statusCode), [200, 200, 200]);
      expect(refreshCalls, 1);
    });

    test('failed refresh clears the saved session', () async {
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/auth/login/')) return json(loginBody());
        if (path.endsWith('/auth/token/refresh/')) {
          return json({'detail': 'invalid'}, 401);
        }
        return json({'detail': 'expired'}, 401);
      });
      final api = AuthApi.custom(client: client, store: MemoryTokenStore());
      await api.login(email: 'c@example.com', password: 'secret');

      await expectLater(
        api.authorizedSend('GET', '/api/v1/me/'),
        throwsA(isA<ApiException>()),
      );
      expect(await api.restoreSession(), isNull);
    });
  });
}

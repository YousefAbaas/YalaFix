import 'package:flutter_test/flutter_test.dart';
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
}

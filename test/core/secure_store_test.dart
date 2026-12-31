import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/security/secure_store.dart';

void main() {
  test('session tokens round-trip and are removed on sign-out', () async {
    final session = SessionStore(MemorySecureStore());
    expect(await session.isSignedIn, isFalse);

    await session.save(access: 'a-token', refresh: 'r-token');
    expect(await session.isSignedIn, isTrue);
    expect(await session.accessToken, 'a-token');
    expect(await session.refreshToken, 'r-token');

    await session.signOut();
    expect(await session.isSignedIn, isFalse);
    expect(await session.refreshToken, isNull);
  });
}

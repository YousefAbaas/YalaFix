import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where secrets live. Tokens and credentials go ONLY through this
/// interface (Keychain / Android Keystore-backed storage) - never through
/// SharedPreferences, files, logs or analytics.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> clear();
}

/// Production implementation (Keychain on iOS, encrypted prefs on Android).
class PlatformSecureStore implements SecureStore {
  PlatformSecureStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      // Android Keystore keys can be invalidated after backup/restore or OS
      // changes; remove the unreadable entry instead of crash-looping.
      await _safeDelete(key);
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException {
      await _safeDelete(key);
      await _storage.write(key: key, value: value);
    }
  }

  @override
  Future<void> delete(String key) => _safeDelete(key);

  @override
  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } on PlatformException {
      // Ignore if underlying keystore entry is already unreadable.
    }
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key);
    } on PlatformException {
      // Ignore if underlying keystore entry is already unreadable.
    }
  }
}

/// In-memory implementation for tests.
class MemorySecureStore implements SecureStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> clear() async => _data.clear();
}

/// Auth tokens on top of a [SecureStore]. Wire it to the login/refresh calls
/// when the backend exists; `signOut` must be called on logout and on any 401
/// that cannot be refreshed.
class SessionStore {
  SessionStore(this._store);
  final SecureStore _store;

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _userKey = 'user_json';

  Future<void> save({required String access, required String refresh}) async {
    await _store.write(_accessKey, access);
    await _store.write(_refreshKey, refresh);
  }

  /// Stores a refreshed access token (the refresh token stays the same).
  Future<void> saveAccess(String access) => _store.write(_accessKey, access);

  /// Non-secret profile (id, email, role) kept so the app can restore the
  /// signed-in state at launch without a network call.
  Future<void> saveUser(String json) => _store.write(_userKey, json);

  Future<String?> get userJson => _store.read(_userKey);

  Future<String?> get accessToken => _store.read(_accessKey);
  Future<String?> get refreshToken => _store.read(_refreshKey);

  Future<bool> get isSignedIn async => (await accessToken)?.isNotEmpty ?? false;

  Future<void> signOut() async {
    await _store.delete(_accessKey);
    await _store.delete(_refreshKey);
    await _store.delete(_userKey);
  }
}

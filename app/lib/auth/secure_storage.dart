import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the session in the platform's protected storage (Android Keystore,
/// Windows credential encryption) instead of plain shared preferences.
class SecureSessionStorage extends LocalStorage {
  const SecureSessionStorage();
  static const _key = 'campuslink.session';
  static const _store = FlutterSecureStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  @override
  Future<String?> accessToken() async {
    try {
      return await _store.read(key: _key);
    } catch (_) {
      // Unreadable data (for example after a device restore): sign in again.
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) =>
      _store.write(key: _key, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _store.delete(key: _key);
}

/// Protected storage for the PKCE code verifier used by email links.
class SecurePkceStorage extends GotrueAsyncStorage {
  const SecurePkceStorage();
  static const _store = FlutterSecureStorage();

  @override
  Future<String?> getItem({required String key}) => _store.read(key: key);

  @override
  Future<void> setItem({required String key, required String value}) =>
      _store.write(key: key, value: value);

  @override
  Future<void> removeItem({required String key}) => _store.delete(key: key);
}

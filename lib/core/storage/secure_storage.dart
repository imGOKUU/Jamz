import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

final secureStorageProvider = Provider<SecureStorage>(
  (ref) => SecureStorage(const FlutterSecureStorage()),
);

/// Keychain (iOS) / Keystore-backed (Android) storage for secrets.
class SecureStorage {
  SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: StorageKeys.accessToken);

  Future<void> writeToken(String token) =>
      _storage.write(key: StorageKeys.accessToken, value: token);

  Future<void> deleteToken() => _storage.delete(key: StorageKeys.accessToken);
}

import 'package:jamz/core/database/app_database.dart';
import 'package:jamz/core/storage/secure_storage.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';

/// Persists the session: token in secure storage, profile in SQLite.
class AuthLocalDataSource {
  const AuthLocalDataSource(this._storage, this._db);

  final SecureStorage _storage;
  final AppDatabase _db;

  static const String _usersTable = 'users';

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await _storage.writeToken(token);
    final Database db = await _db.database;
    await db.transaction((txn) async {
      // Only one signed-in user is kept on the device.
      await txn.delete(_usersTable);
      await txn.insert(_usersTable, user.toRow());
    });
  }

  Future<String?> readToken() => _storage.readToken();

  Future<UserModel?> readUser() async {
    final Database db = await _db.database;
    final List<Map<String, Object?>> rows = await db.query(
      _usersTable,
      limit: 1,
    );
    return rows.isEmpty ? null : UserModel.fromRow(rows.first);
  }

  Future<void> clear() async {
    await _storage.deleteToken();
    final Database db = await _db.database;
    await db.delete(_usersTable);
  }
}

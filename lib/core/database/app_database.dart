import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'migrations/migrations.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Local SQLite database. Opens lazily on first use and runs any pending
/// [migrations] in order.
class AppDatabase {
  static const String _fileName = 'jamz.db';

  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final String path = p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: latestSchemaVersion,
      onCreate: (db, version) => _migrate(db, 0, version),
      onUpgrade: _migrate,
    );
  }

  Future<void> _migrate(Database db, int from, int to) async {
    for (int version = from + 1; version <= to; version++) {
      for (final String sql in migrations[version] ?? const <String>[]) {
        await db.execute(sql);
      }
    }
  }

  Future<void> close() async {
    final Future<Database>? pending = _database;
    _database = null;
    if (pending != null) await (await pending).close();
  }
}

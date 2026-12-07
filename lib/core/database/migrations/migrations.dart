/// Schema migrations, keyed by the database version they upgrade *to*.
///
/// To change the schema: add a new entry with the next version number and
/// its SQL. Never edit a migration that has already shipped.
const Map<int, List<String>> migrations = {
  1: [
    '''
    CREATE TABLE users (
      id TEXT PRIMARY KEY,
      full_name TEXT NOT NULL,
      email TEXT NOT NULL,
      phone TEXT,
      email_verified INTEGER NOT NULL DEFAULT 0,
      phone_verified INTEGER NOT NULL DEFAULT 0,
      kyc_status TEXT,
      created_at TEXT
    )
    ''',
  ],
};

/// Latest schema version.
int get latestSchemaVersion => migrations.keys.reduce((a, b) => a > b ? a : b);

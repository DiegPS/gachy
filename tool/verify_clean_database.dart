import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln(
      'Usage: dart run tool/verify_clean_database.dart <database>',
    );
    exitCode = 64;
    return;
  }

  final databaseFile = File(arguments.single);
  if (!databaseFile.existsSync()) {
    stderr.writeln('Database was not created: ${databaseFile.path}');
    exitCode = 1;
    return;
  }

  final database = sqlite3.open(databaseFile.path, mode: OpenMode.readOnly);
  try {
    final integrity = database
        .select('PRAGMA integrity_check;')
        .single
        .values
        .single;
    if (integrity != 'ok') {
      throw StateError('SQLite integrity check failed: $integrity');
    }

    final version = database.userVersion;
    final accountCount = _count(database, 'accounts');
    final wishCount = _count(database, 'wishes');
    final demoMarkers =
        database.select('''
      SELECT COUNT(*) AS count
      FROM accounts
      WHERE lower(uid) LIKE '%demo%'
         OR lower(COALESCE(nickname, '')) LIKE '%demo%';
    ''').single['count']
            as int;

    if (accountCount != 0 || wishCount != 0 || demoMarkers != 0) {
      throw StateError(
        'Clean database contains unexpected data: '
        'accounts=$accountCount, wishes=$wishCount, demoMarkers=$demoMarkers',
      );
    }

    stdout.writeln(
      'CLEAN_DATABASE_OK schema=$version accounts=$accountCount '
      'wishes=$wishCount demoMarkers=$demoMarkers',
    );
  } finally {
    database.dispose();
  }
}

int _count(Database database, String table) {
  return database
          .select('SELECT COUNT(*) AS count FROM $table;')
          .single['count']
      as int;
}

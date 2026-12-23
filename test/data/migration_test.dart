import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/db/app_database.dart';

/// The `tasks` table exactly as version 1.0 of the app created it.
const _schema1 = '''
CREATE TABLE tasks (
  id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  done INTEGER NOT NULL DEFAULT 0 CHECK (done IN (0, 1)),
  created_at INTEGER NOT NULL,
  sort_order INTEGER NOT NULL,
  due_date INTEGER NULL,
  note TEXT NULL,
  high_priority INTEGER NOT NULL DEFAULT 0 CHECK (high_priority IN (0, 1))
);
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schema 1 upgrades to 2 without losing tasks', () async {
    final due = DateTime(2026, 12, 24);
    final dueSeconds = due.millisecondsSinceEpoch ~/ 1000;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(_schema1);
          raw.execute(
            'INSERT INTO tasks VALUES '
            "(4, 'Call the dentist', 0, 1700000000, 0, $dueSeconds, 'Card', 1),"
            "(9, 'Water the plants', 1, 1700000100, 1, NULL, NULL, 0)",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);

    final rows = await db.customSelect('SELECT * FROM tasks ORDER BY id').get();
    expect(rows, hasLength(2));
    final first = rows[0].data, second = rows[1].data;
    expect(first['id'], 4);
    expect(first['title'], 'Call the dentist');
    expect(first['note'], 'Card');
    expect(first['due_date'], dueSeconds);
    expect(first['created_at'], 1700000000);
    expect(first['priority'], 3, reason: 'High stays High');
    expect(first['list_id'], isNull, reason: 'null means Inbox');
    expect(first['parent_id'], isNull);
    expect(first.containsKey('high_priority'), isFalse);
    expect(second['done'], 1);
    expect(second['priority'], 0);

    for (final table in ['lists', 'sections', 'labels', 'task_labels']) {
      final count = await db
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle();
      expect(count.data['n'], 0, reason: table);
    }
  });
}

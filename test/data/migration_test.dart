import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/db/app_database.dart';
import 'package:to_do_app/data/repositories/drift_task_repository.dart';
import 'package:to_do_app/domain/task.dart';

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

/// All tables exactly as database version 2 created them.
const _schema2 = '''
CREATE TABLE "tasks" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "title" TEXT NOT NULL, "done" INTEGER NOT NULL DEFAULT 0 CHECK ("done" IN (0, 1)), "created_at" INTEGER NOT NULL, "sort_order" INTEGER NOT NULL, "due_date" INTEGER NULL, "note" TEXT NULL, "priority" INTEGER NOT NULL DEFAULT 0, "list_id" INTEGER NULL, "section_id" INTEGER NULL, "parent_id" INTEGER NULL);
CREATE TABLE "lists" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "color" TEXT NOT NULL, "parent_id" INTEGER NULL, "favourite" INTEGER NOT NULL DEFAULT 0 CHECK ("favourite" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "sort_order" INTEGER NOT NULL);
CREATE TABLE "sections" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "list_id" INTEGER NOT NULL, "name" TEXT NOT NULL, "folded" INTEGER NOT NULL DEFAULT 0 CHECK ("folded" IN (0, 1)), "sort_order" INTEGER NOT NULL);
CREATE TABLE "labels" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL);
CREATE TABLE "task_labels" ("task_id" INTEGER NOT NULL, "label_id" INTEGER NOT NULL, PRIMARY KEY ("task_id", "label_id"));
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schema 1 upgrades to the newest without losing tasks', () async {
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
  test('schema 2 upgrades to the newest and keeps everything', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(_schema2);
          raw.execute(
            'INSERT INTO tasks (id, title, done, created_at, sort_order, '
            'priority, list_id) VALUES '
            "(3, 'Book the venue', 0, 1700000000, 0, 2, 1)",
          );
          raw.execute(
            'INSERT INTO lists (id, name, color, sort_order) '
            "VALUES (1, 'Party', 'rose', 0)",
          );
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);
    final data = await DriftTaskRepository(db).fetchSnapshot();
    final t = data.tasks.single;
    expect(
      (t.title, t.priority, t.listId),
      ('Book the venue', Priority.medium, 1),
    );
    expect(
      (t.dueTime, t.repeat, t.deadline, t.duration),
      (null, null, null, null),
    );
    expect(t.reminders, isEmpty);
    expect(data.lists.single.name, 'Party');
    expect(data.filters, isEmpty);
    expect(data.completions, isEmpty);
    expect(data.comments, isEmpty);
    expect(data.templates, isEmpty);
  });
}

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/organise.dart' show ListColor;
import '../../domain/task.dart' show Priority;

part 'app_database.g.dart';

// Links between tables are plain ids. The repository removes or repairs
// dependent rows itself, so a restore never depends on insert order.

@DataClassName('TaskRow')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 500)();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get sortOrder => integer()();
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// Minutes after midnight.
  IntColumn get dueTime => integer().nullable()();
  IntColumn get duration => integer().nullable()();
  DateTimeColumn get deadline => dateTime().nullable()();

  /// See `Repeat.encode`.
  TextColumn get repeat => text().nullable()();

  /// Minutes before the due time, separated by commas.
  TextColumn get reminders => text().withDefault(const Constant(''))();
  TextColumn get note => text().nullable()();
  IntColumn get priority =>
      intEnum<Priority>().withDefault(const Constant(0))();

  /// Null means the Inbox.
  IntColumn get listId => integer().nullable()();
  IntColumn get sectionId => integer().nullable()();
  IntColumn get parentId => integer().nullable()();
}

@DataClassName('ListRow')
class Lists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get color => textEnum<ListColor>()();
  IntColumn get parentId => integer().nullable()();
  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
}

@DataClassName('SectionRow')
class Sections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  BoolColumn get folded => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
}

@DataClassName('LabelRow')
class Labels extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
}

class TaskLabels extends Table {
  IntColumn get taskId => integer()();
  IntColumn get labelId => integer()();

  @override
  Set<Column> get primaryKey => {taskId, labelId};
}

@DataClassName('FilterRow')
class Filters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// See `TaskQuery.encode`.
  TextColumn get query => text()();
  IntColumn get sortOrder => integer()();
}

@DataClassName('CompletionRow')
class Completions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId => integer()();
  TextColumn get title => text()();
  DateTimeColumn get at => dateTime()();
}

@DataClassName('CommentRow')
class Comments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get content => text().withDefault(const Constant(''))();
  TextColumn get file => text().nullable()();
  TextColumn get fileName => text().nullable()();
}

@DataClassName('TemplateRow')
class Templates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// See `ListTemplate.content`.
  TextColumn get content => text()();
}

@DriftDatabase(
  tables: [
    Tasks,
    Lists,
    Sections,
    Labels,
    TaskLabels,
    Filters,
    Completions,
    Comments,
    Templates,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database, or [executor] in tests.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'rodtodo'));

  List<GeneratedColumn> get _addedIn3 => [
    tasks.dueTime,
    tasks.duration,
    tasks.deadline,
    tasks.repeat,
    tasks.reminders,
  ];

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await transaction(() async {
          await m.createTable(lists);
          await m.createTable(sections);
          await m.createTable(labels);
          await m.createTable(taskLabels);
          // Rebuilds `tasks`: high_priority becomes a priority of 3 (high).
          await m.alterTable(
            TableMigration(
              tasks,
              newColumns: [
                tasks.listId,
                tasks.sectionId,
                tasks.parentId,
                ..._addedIn3,
              ],
              columnTransformer: {
                tasks.priority: const CustomExpression<int>(
                  'CASE WHEN high_priority = 1 THEN 3 ELSE 0 END',
                ),
              },
            ),
          );
        });
      } else if (from < 3) {
        // Not after the step above: it already builds the newest table.
        for (final column in _addedIn3) {
          await m.addColumn(tasks, column);
        }
      }
      if (from < 4) await m.createTable(filters);
      if (from < 5) {
        await m.createTable(completions);
        await m.createTable(comments);
        await m.createTable(templates);
      }
    },
  );
}

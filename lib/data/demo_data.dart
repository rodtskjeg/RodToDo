import '../domain/extras.dart';
import '../domain/organise.dart';
import '../domain/repeat.dart';
import '../domain/task.dart';
import 'repositories/task_repository.dart';

/// Fills an empty database with sample tasks for screenshots and demos.
/// Only used when the app runs with `--dart-define=DEMO=true`.
Future<void> seedDemoData(TaskRepository repo, DateTime today) async {
  if ((await repo.fetchAll()).isNotEmpty) return;
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);

  final personal = await repo.addList(name: 'Personal', color: ListColor.blue);
  final party = await repo.addList(
    name: 'Summer party',
    color: ListColor.rose,
    parentId: personal.id,
  );
  final work = await repo.addList(
    name: 'Work',
    color: ListColor.violet,
    favourite: true,
  );
  final place = await repo.addSection(listId: party.id, name: 'Place');
  final food = await repo.addSection(listId: party.id, name: 'Food');
  final phone = await repo.addLabel('phone');
  final quick = await repo.addLabel('quick');

  Future<Task> add(TaskDraft draft, {bool done = false}) async {
    final task = await repo.add(draft);
    if (done) await repo.update(task.copyWith(done: true));
    return task;
  }

  await add(
    TaskDraft(
      title: 'Call the dentist',
      dueDate: day(-1),
      priority: Priority.high,
      note: 'Ask about the cleaning appointment in January.',
      listId: personal.id,
      labelIds: {phone.id},
    ),
  );
  await add(
    TaskDraft(
      title: 'Prepare the project meeting',
      dueDate: day(0),
      dueTime: 14 * 60,
      duration: 45,
      deadline: day(1),
      priority: Priority.medium,
      listId: work.id,
    ),
  );
  await add(
    TaskDraft(
      title: 'Pay the electricity bill',
      dueDate: day(0),
      labelIds: {quick.id},
    ),
  );
  await add(
    TaskDraft(
      title: 'Water the plants',
      dueDate: day(0),
      repeat: const Repeat(every: 3, unit: RepeatUnit.day),
    ),
    done: true,
  );
  await add(
    TaskDraft(
      title: 'Pick a date with everyone',
      dueDate: day(1),
      priority: Priority.high,
      listId: party.id,
    ),
  );
  final venue = await add(
    TaskDraft(
      title: 'Book the venue',
      dueDate: day(3),
      note: 'Room for 25 people, with a garden.',
      listId: party.id,
      sectionId: place.id,
      labelIds: {phone.id},
    ),
  );
  for (final (title, done) in [
    ('Compare three offers', true),
    ('Visit the favourite', false),
    ('Pay the deposit', false),
  ]) {
    await add(
      TaskDraft(
        title: title,
        listId: party.id,
        sectionId: place.id,
        parentId: venue.id,
      ),
      done: done,
    );
  }
  await add(
    TaskDraft(
      title: 'Check the parking',
      priority: Priority.low,
      listId: party.id,
      sectionId: place.id,
    ),
  );
  await add(
    TaskDraft(
      title: 'Order the cake',
      dueDate: day(6),
      listId: party.id,
      sectionId: food.id,
    ),
  );
  await add(const TaskDraft(title: 'Buy oat milk and coffee beans'));
  await add(const TaskDraft(title: 'Return library books'), done: true);

  // History for the progress screen: six days that reached the goal.
  const titles = ['Water the plants', 'Go for a run', 'Read 20 pages'];
  const perDay = [2, 6, 5, 7, 5, 8, 5];
  await repo.apply(
    Changes(
      saveCompletions: [
        for (final (ago, count) in perDay.indexed)
          for (var i = 0; i < count; i++)
            Completion(
              id: 1000 + ago * 10 + i,
              taskId: 0,
              title: titles[i % titles.length],
              at: DateTime(today.year, today.month, today.day - ago, 0, i * 7),
            ),
      ],
    ),
  );
}

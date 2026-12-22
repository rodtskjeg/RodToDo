import '../domain/task.dart';
import 'repositories/task_repository.dart';

/// Fills an empty database with sample tasks for screenshots and demos.
/// Only used when the app runs with `--dart-define=DEMO=true`.
Future<void> seedDemoData(TaskRepository repo, DateTime today) async {
  if ((await repo.fetchAll()).isNotEmpty) return;
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  final drafts = [
    TaskDraft(
      title: 'Call the dentist',
      dueDate: day(-1),
      highPriority: true,
      note: 'Ask about the cleaning appointment in January.',
    ),
    TaskDraft(title: 'Review PR for the crypto app', dueDate: day(0)),
    TaskDraft(title: 'Pay the electricity bill', dueDate: day(0)),
    TaskDraft(title: 'Water the plants', dueDate: day(0)),
    TaskDraft(title: 'Write the migration test', dueDate: day(1)),
    TaskDraft(
      title: 'Book a train to Hannover',
      dueDate: day(3),
      note: 'ICE before 9:00, window seat.',
    ),
    TaskDraft(title: 'Renew passport', dueDate: day(6), highPriority: true),
    const TaskDraft(title: 'Buy oat milk and coffee beans'),
    const TaskDraft(title: 'Return library books'),
  ];
  for (final d in drafts) {
    await repo.add(d);
  }
  const done = {'Water the plants', 'Return library books'};
  for (final t in await repo.fetchAll()) {
    if (done.contains(t.title)) await repo.update(t.copyWith(done: true));
  }
}

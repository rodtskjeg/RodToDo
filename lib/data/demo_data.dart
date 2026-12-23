import '../domain/task.dart';
import 'repositories/task_repository.dart';

/// Fills an empty database with sample tasks for screenshots and demos.
/// Only used when the app runs with `--dart-define=DEMO=true`.
Future<void> seedDemoData(TaskRepository repo, DateTime today) async {
  if ((await repo.fetchAll()).isNotEmpty) return;
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  final drafts = [
    TaskDraft(title: 'Call the dentist', dueDate: day(-1), highPriority: true),
    TaskDraft(title: 'Review PR for the crypto app', dueDate: day(0)),
    TaskDraft(title: 'Pay the electricity bill', dueDate: day(0)),
    TaskDraft(title: 'Book a train to Hannover', dueDate: day(3)),
    const TaskDraft(title: 'Buy oat milk and coffee beans'),
    const TaskDraft(title: 'Water the plants'),
  ];
  for (final d in drafts) {
    await repo.add(d);
  }
  final all = await repo.fetchAll();
  for (final t in all.skip(4)) {
    await repo.update(t.copyWith(done: true));
  }
}

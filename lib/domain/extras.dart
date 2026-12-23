import 'package:flutter/foundation.dart';

/// One time a task was completed. Stays when the task is deleted.
@immutable
class Completion {
  const Completion({
    required this.id,
    required this.taskId,
    required this.title,
    required this.at,
  });

  final int id, taskId;
  final String title;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is Completion &&
      other.id == id &&
      other.taskId == taskId &&
      other.title == title &&
      other.at.isAtSameMomentAs(at);

  @override
  int get hashCode => Object.hash(id, taskId, title);
}

/// A remark on a task, a file, or both.
@immutable
class Comment {
  const Comment({
    required this.id,
    required this.taskId,
    required this.createdAt,
    this.text = '',
    this.file,
    this.fileName,
  });

  final int id, taskId;
  final DateTime createdAt;
  final String text;

  /// Name in the app's folder; [fileName] is the original name.
  final String? file, fileName;

  bool get isImage => RegExp(
    r'\.(jpe?g|png|gif|webp|bmp)$',
    caseSensitive: false,
  ).hasMatch(file ?? '');

  @override
  bool operator ==(Object other) =>
      other is Comment &&
      other.id == id &&
      other.taskId == taskId &&
      other.createdAt.isAtSameMomentAs(createdAt) &&
      other.text == text &&
      other.file == file &&
      other.fileName == fileName;

  @override
  int get hashCode => Object.hash(id, taskId, text, file, fileName);
}

/// A list to start new lists from. [content] has one line per entry:
/// `# Section`, `- Task`, and two more spaces per sub-task level.
@immutable
class ListTemplate {
  const ListTemplate({
    required this.id,
    required this.name,
    required this.content,
  });

  final int id;
  final String name, content;

  @override
  bool operator ==(Object other) =>
      other is ListTemplate &&
      other.id == id &&
      other.name == name &&
      other.content == content;

  @override
  int get hashCode => Object.hash(id, name, content);
}

/// Completed tasks per day, compared with a daily goal.
class Progress {
  Progress(Iterable<Completion> completions, DateTime today, this.goal)
    : _today = DateTime(today.year, today.month, today.day) {
    for (final c in completions) {
      final at = c.at.toLocal();
      final day = DateTime(at.year, at.month, at.day);
      _perDay[day] = (_perDay[day] ?? 0) + 1;
    }
  }

  /// Tasks per day; 0 means no goal.
  final int goal;
  final DateTime _today;
  final _perDay = <DateTime, int>{};

  int on(DateTime day) => _perDay[day] ?? 0;
  int get today => on(_today);

  DateTime _ago(int days) =>
      DateTime(_today.year, _today.month, _today.day - days);

  /// The last seven days, today last.
  List<(DateTime, int)> get week => [
    for (var i = 6; i >= 0; i--) (_ago(i), on(_ago(i))),
  ];

  /// Days in a row that reached the goal. Today only counts once it does,
  /// and does not break the streak before.
  int get streak {
    if (goal == 0) return 0;
    var days = today >= goal ? 1 : 0;
    for (var i = 1; on(_ago(i)) >= goal; i++) {
      days++;
    }
    return days;
  }
}

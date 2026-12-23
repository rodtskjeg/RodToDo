import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/domain/reminder.dart';
import 'package:to_do_app/domain/repeat.dart';
import 'package:to_do_app/domain/task.dart';

void main() {
  DateTime d(int month, int day, [int year = 2026]) =>
      DateTime(year, month, day);
  const day = Repeat(unit: RepeatUnit.day);
  const week = Repeat(unit: RepeatUnit.week);
  const month = Repeat(unit: RepeatUnit.month);

  group('next', () {
    test('daily moves one day on; missed days do not pile up', () {
      expect(day.next(due: d(12, 23), today: d(12, 23)), d(12, 24));
      expect(day.next(due: d(12, 10), today: d(12, 23)), d(12, 24));
      expect(day.next(due: d(12, 25), today: d(12, 23)), d(12, 26));
    });

    test('every 3 days keeps its rhythm, or restarts after completion', () {
      final r = day.copyWith(every: 3);
      expect(r.next(due: d(12, 20), today: d(12, 21)), d(12, 23));
      expect(r.next(due: d(12, 20), today: d(12, 23)), d(12, 26));
      expect(
        r.copyWith(afterDone: true).next(due: d(12, 20), today: d(12, 21)),
        d(12, 24),
      );
    });

    test('weekly keeps the weekday across the year', () {
      expect(week.next(due: d(12, 28), today: d(12, 28)), d(1, 4, 2027));
    });

    test('chosen weekdays, every second week', () {
      // Monday 21 December 2026.
      final r = week.copyWith(every: 2, weekdays: {1, 3});
      expect(r.next(due: d(12, 21), today: d(12, 21)), d(12, 23));
      expect(r.next(due: d(12, 23), today: d(12, 23)), d(1, 4, 2027));
    });

    test('workdays skip the weekend', () {
      expect(Repeat.workdays.next(due: d(12, 25), today: d(12, 25)), d(12, 28));
    });

    test('the 31st uses the last day of short months and comes back', () {
      final r = month.startingOn(d(1, 31));
      expect(r.next(due: d(1, 31), today: d(1, 31)), d(2, 28));
      expect(r.next(due: d(2, 28), today: d(2, 28)), d(3, 31));
    });

    test('29 February repeats yearly', () {
      final r = const Repeat(unit: RepeatUnit.year).startingOn(d(2, 29, 2028));
      expect(
        r.next(due: d(2, 29, 2028), today: d(2, 29, 2028)),
        d(2, 28, 2029),
      );
      expect(
        r.next(due: d(2, 28, 2031), today: d(2, 28, 2031)),
        d(2, 29, 2032),
      );
    });

    test('clock changes do not shift the day', () {
      expect(day.next(due: d(3, 28), today: d(3, 28)), d(3, 29));
      expect(day.next(due: d(3, 29), today: d(3, 29)), d(3, 30));
      expect(day.next(due: d(10, 25), today: d(10, 25)), d(10, 26));
    });
  });

  test('stored text round-trips; broken text is ignored', () {
    for (final r in [
      day.copyWith(every: 3, afterDone: true),
      week.copyWith(every: 2, weekdays: {3, 1}),
      month.startingOn(d(1, 31)),
    ]) {
      expect(Repeat.tryDecode(r.encode()), r);
    }
    for (final bad in [null, '', '0d', '1x', '1w:8', '1m@40', 'abc']) {
      expect(Repeat.tryDecode(bad), isNull, reason: '$bad');
    }
  });

  test('reminders: only open, future ones, soonest first, limited', () {
    Task t(int id, int? time, Set<int> reminders, {bool done = false}) => Task(
      id: id,
      title: '$id',
      createdAt: d(12, 1),
      sortOrder: id,
      done: done,
      dueDate: d(12, 24),
      dueTime: time,
      reminders: reminders,
    );
    final all = upcomingReminders([
      t(1, 9 * 60, {0, 60}),
      t(2, 30, {60}),
      t(3, 600, {0}, done: true),
      t(4, null, {0}),
    ], DateTime(2026, 12, 24, 8));
    expect(all.map((r) => (r.taskId, r.at)), [
      (1, DateTime(2026, 12, 24, 9)),
    ], reason: '8:00 is now, 23:30 the day before has passed');
    expect(
      upcomingReminders([
        for (var i = 0; i < 80; i++) t(i, 600, {0}),
      ], d(12, 23)),
      hasLength(60),
    );
  });

  test('tidied drops details that need a date or time', () {
    final t = Task(
      id: 1,
      title: 'x',
      createdAt: d(12, 1),
      sortOrder: 0,
      dueTime: 540,
      duration: 30,
      repeat: day,
      reminders: const {0},
      deadline: d(12, 30),
    ).tidied;
    expect((t.dueTime, t.duration, t.repeat), (null, null, null));
    expect(t.reminders, isEmpty);
    expect(t.deadline, d(12, 30));
  });
}

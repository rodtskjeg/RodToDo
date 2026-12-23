import 'dart:math' show min;

import 'package:flutter/foundation.dart';

enum RepeatUnit { day, week, month, year }

/// How a task comes back after it is completed.
@immutable
class Repeat {
  const Repeat({
    this.every = 1,
    required this.unit,
    this.weekdays = const {},
    this.monthDay,
    this.afterDone = false,
  }) : assert(every > 0);

  /// Monday to Friday.
  static const workdays = Repeat(
    unit: RepeatUnit.week,
    weekdays: {1, 2, 3, 4, 5},
  );

  final int every;
  final RepeatUnit unit;

  /// For weeks: 1 = Monday to 7 = Sunday. Empty means the day it is due.
  final Set<int> weekdays;

  /// For months and years: the wanted day, so "the 31st" survives February.
  final int? monthDay;

  /// Counts from the day of completion instead of the due date.
  final bool afterDone;

  Repeat copyWith({
    int? every,
    RepeatUnit? unit,
    Set<int>? weekdays,
    int? Function()? monthDay,
    bool? afterDone,
  }) => Repeat(
    every: every ?? this.every,
    unit: unit ?? this.unit,
    weekdays: weekdays ?? this.weekdays,
    monthDay: monthDay != null ? monthDay() : this.monthDay,
    afterDone: afterDone ?? this.afterDone,
  );

  /// This rule tied to a due date the user picked.
  Repeat startingOn(DateTime due) => copyWith(
    monthDay: () =>
        unit == RepeatUnit.month || unit == RepeatUnit.year ? due.day : null,
  );

  /// First day on or after [from] that fits the rule.
  DateTime firstFrom(DateTime from) {
    if (unit != RepeatUnit.week || weekdays.isEmpty) return from;
    var d = from;
    while (!weekdays.contains(d.weekday)) {
      d = _plus(d, 1);
    }
    return d;
  }

  /// The next due day after completing a task due on [due] on [today].
  /// Always later than both, so missed days do not pile up.
  DateTime next({required DateTime due, required DateTime today}) {
    final start = afterDone ? today : due;
    final after = afterDone || due.isBefore(today) ? today : due;
    switch (unit) {
      case RepeatUnit.day:
        return _plus(start, (_days(start, after) ~/ every + 1) * every);
      case RepeatUnit.week:
        final days = weekdays.isEmpty ? {start.weekday} : weekdays;
        final monday = _plus(start, 1 - start.weekday);
        var d = _plus(after, 1);
        while (!days.contains(d.weekday) ||
            (_days(monday, d) ~/ 7) % every != 0) {
          d = _plus(d, 1);
        }
        return d;
      case RepeatUnit.month:
      case RepeatUnit.year:
        final step = unit == RepeatUnit.year ? every * 12 : every;
        final day = afterDone ? start.day : monthDay ?? start.day;
        for (var months = step; ; months += step) {
          final last = DateTime(start.year, start.month + months + 1, 0);
          final d = DateTime(last.year, last.month, min(day, last.day));
          if (d.isAfter(after)) return d;
        }
    }
  }

  static DateTime _plus(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static int _days(DateTime a, DateTime b) => DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  /// Compact text for storage, for example `2w:1,3`, `1m@31` or `3d!`.
  String encode() => [
    every,
    unit.name[0],
    if (weekdays.isNotEmpty) ':${(weekdays.toList()..sort()).join(',')}',
    if (monthDay != null) '@$monthDay',
    if (afterDone) '!',
  ].join();

  static final _format = RegExp(
    r'^([1-9]\d{0,2})([dwmy])(?::([1-7](?:,[1-7])*))?(?:@(\d{1,2}))?(!)?$',
  );

  /// Returns null for text that is not a valid rule.
  static Repeat? tryDecode(String? text) {
    final m = text == null ? null : _format.firstMatch(text);
    if (m == null) return null;
    final day = m[4] == null ? null : int.parse(m[4]!);
    if (day != null && (day < 1 || day > 31)) return null;
    return Repeat(
      every: int.parse(m[1]!),
      unit: RepeatUnit.values.firstWhere((u) => u.name[0] == m[2]),
      weekdays: {...?m[3]?.split(',').map(int.parse)},
      monthDay: day,
      afterDone: m[5] != null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Repeat && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;

  @override
  String toString() => 'Repeat(${encode()})';
}

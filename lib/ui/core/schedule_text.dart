import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repeat.dart';
import '../../l10n/app_localizations.dart';

/// "09:00" or "9:00 AM", following the phone's setting.
String timeText(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// "45 min", "1 h 30 min" or "1 day".
String lengthText(AppLocalizations l, int minutes) {
  if (minutes >= 1440 && minutes % 1440 == 0) {
    return l.lengthDays(minutes ~/ 1440);
  }
  final h = minutes ~/ 60, m = minutes % 60;
  return [
    if (h > 0) l.lengthHours(h),
    if (m > 0 || h == 0) l.lengthMinutes(m),
  ].join(' ');
}

String reminderText(AppLocalizations l, int before) =>
    before == 0 ? l.reminderAtTime : l.reminderBefore(lengthText(l, before));

/// Short weekday name; 1 = Monday.
String weekdayText(BuildContext context, int weekday) => DateFormat.E(
  Localizations.localeOf(context).toLanguageTag(),
).format(DateTime(2024, 1, weekday)); // 1 January 2024 was a Monday.

String repeatText(BuildContext context, Repeat r) {
  final l = AppLocalizations.of(context);
  var text = switch (r.unit) {
    RepeatUnit.day => r.every == 1 ? l.repeatEveryDay : l.repeatDays(r.every),
    RepeatUnit.week =>
      r.every == 1 ? l.repeatEveryWeek : l.repeatWeeks(r.every),
    RepeatUnit.month =>
      r.every == 1 ? l.repeatEveryMonth : l.repeatMonths(r.every),
    RepeatUnit.year =>
      r.every == 1 ? l.repeatEveryYear : l.repeatYears(r.every),
  };
  if (r.weekdays.isNotEmpty) {
    final days = r.weekdays.toList()..sort();
    text = r.copyWith(afterDone: false) == Repeat.workdays
        ? l.repeatWorkdays
        : '$text: ${days.map((d) => weekdayText(context, d)).join(', ')}';
  }
  return r.afterDone ? l.repeatFromDone(text) : text;
}

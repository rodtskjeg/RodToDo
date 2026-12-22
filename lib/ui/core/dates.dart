import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from [today] to [day]; safe across daylight-saving changes.
int daysBetween(DateTime today, DateTime day) =>
    DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

/// "Today", "Tomorrow", "Yesterday", a weekday within the next week, or a
/// short date.
String dayLabel(BuildContext context, DateTime day, DateTime today) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  final diff = daysBetween(today, day);
  if (diff == 0) return l.dueToday;
  if (diff == 1) return l.dueTomorrow;
  if (diff == -1) return l.dueYesterday;
  if (diff > 1 && diff < 7) return DateFormat.E(locale).format(day);
  return DateFormat.MMMd(locale).format(day);
}

String longDate(BuildContext context, DateTime day) => DateFormat.MMMMEEEEd(
  Localizations.localeOf(context).toLanguageTag(),
).format(day);

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import 'rod_sheet.dart';

class Option<T> {
  const Option(this.value, this.label, {this.icon, this.dot, this.depth = 0});
  final T value;
  final String label;
  final IconData? icon;

  /// Colour dot shown instead of an icon, for lists.
  final Color? dot;

  /// Indents sub-lists.
  final int depth;
}

/// A bottom sheet with a short list of choices. Returns the chosen option,
/// or null when dismissed.
Future<Option<T>?> showOptionsSheet<T>(
  BuildContext context, {
  required String title,
  required List<Option<T>> options,
  T? selected,
}) {
  final c = context.rod;
  return showModalBottomSheet<Option<T>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: c.scrim,
    builder: (context) => Material(
      color: Color.alphaBlend(c.glassStrong, c.bgBase),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: c.borderGlass),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(RodRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(title, style: context.text.titleLarge),
              ),
              for (final o in options)
                ListTile(
                  contentPadding: EdgeInsets.only(
                    left: 16 + o.depth * 28,
                    right: 16,
                  ),
                  leading: o.dot != null
                      ? SizedBox(
                          width: 24,
                          child: Icon(Icons.circle, size: 12, color: o.dot),
                        )
                      : o.icon == null
                      ? null
                      : Icon(o.icon, color: c.icon),
                  title: Text(o.label, style: context.text.bodyLarge),
                  trailing: o.value == selected && selected != null
                      ? Icon(Icons.check_rounded, color: c.accent)
                      : null,
                  selected: o.value == selected && selected != null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(RodRadius.md),
                  ),
                  minTileHeight: 52,
                  onTap: () => Navigator.of(context).pop(o),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Choose any number of [options]; every tap calls [onChanged] at once.
Future<void> showMultiPicker<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required Set<T> selected,
  required ValueChanged<Set<T>> onChanged,
}) {
  var now = selected;
  return showRodSheet<void>(
    context,
    title: title,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: value, value: name) in options.entries)
            ListTile(
              title: Text(name, style: context.text.bodyLarge),
              trailing: now.contains(value)
                  ? Icon(Icons.check_rounded, color: context.rod.icon)
                  : null,
              selected: now.contains(value),
              minTileHeight: 52,
              onTap: () {
                setState(
                  () => now = now.contains(value)
                      ? now.difference({value})
                      : {...now, value},
                );
                onChanged(now);
              },
            ),
          const SizedBox(height: RodSpace.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context).doneAction),
          ),
        ],
      ),
    ),
  );
}

enum _DateChoice { today, tomorrow, nextWeek, pick, none }

/// Asks for a due date. Returns `(changed, date)`; `changed` is false when
/// the user dismissed the sheet.
Future<(bool, DateTime?)> pickDueDate(
  BuildContext context, {
  required DateTime today,
  DateTime? current,
  String? title,
  String? noneLabel,
}) async {
  final l = AppLocalizations.of(context);
  final choice = await showOptionsSheet<_DateChoice>(
    context,
    title: title ?? l.dueDateLabel,
    options: [
      Option(_DateChoice.today, l.dueToday, icon: Icons.today_outlined),
      Option(
        _DateChoice.tomorrow,
        l.dueTomorrow,
        icon: Icons.wb_sunny_outlined,
      ),
      Option(
        _DateChoice.nextWeek,
        l.dateNextWeek,
        icon: Icons.date_range_outlined,
      ),
      Option(_DateChoice.pick, l.datePick, icon: Icons.event_outlined),
      Option(
        _DateChoice.none,
        noneLabel ?? l.dateNone,
        icon: Icons.event_busy_outlined,
      ),
    ],
  );
  if (choice == null) return (false, current);
  DateTime plus(int d) => DateTime(today.year, today.month, today.day + d);
  switch (choice.value) {
    case _DateChoice.today:
      return (true, plus(0));
    case _DateChoice.tomorrow:
      return (true, plus(1));
    case _DateChoice.nextWeek:
      return (true, plus(7));
    case _DateChoice.none:
      return (true, null);
    case _DateChoice.pick:
      if (!context.mounted) return (false, current);
      final picked = await showDatePicker(
        context: context,
        initialDate: current ?? today,
        firstDate: DateTime(today.year - 5),
        lastDate: DateTime(today.year + 10),
      );
      return picked == null ? (false, current) : (true, picked);
  }
}

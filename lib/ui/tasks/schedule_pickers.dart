import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/reminder_scheduler.dart';
import '../../domain/repeat.dart';
import '../../l10n/app_localizations.dart';
import '../core/schedule_text.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/options_sheet.dart';
import '../widgets/rod_chip.dart';
import '../widgets/rod_sheet.dart';

/// Result of a picker; `changed` is false when it was dismissed.
typedef Picked<T> = ({bool changed, T? value});

/// Asks for a time of day in minutes after midnight.
Future<Picked<int>> pickTime(BuildContext context, int? current) async {
  final l = AppLocalizations.of(context);
  const other = -1, none = -2;
  final choice = await showOptionsSheet<int>(
    context,
    title: l.timeLabel,
    selected: current,
    options: [
      for (final (time, icon) in const [
        (9 * 60, Icons.wb_twilight_rounded),
        (12 * 60, Icons.wb_sunny_outlined),
        (15 * 60, Icons.light_mode_outlined),
        (18 * 60, Icons.nights_stay_outlined),
      ])
        Option(time, timeText(context, time), icon: icon),
      Option(other, l.timePick, icon: Icons.schedule_rounded),
      Option(none, l.timeNone, icon: Icons.timer_off_outlined),
    ],
  );
  if (choice == null) return (changed: false, value: current);
  if (choice.value == none) return (changed: true, value: null);
  if (choice.value != other) return (changed: true, value: choice.value);
  if (!context.mounted) return (changed: false, value: current);
  final start = current ?? 9 * 60;
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
  );
  return picked == null
      ? (changed: false, value: current)
      : (changed: true, value: picked.hour * 60 + picked.minute);
}

/// Asks how long a task takes, in minutes.
Future<Picked<int>> pickDuration(BuildContext context, int? current) async {
  final l = AppLocalizations.of(context);
  final choice = await showOptionsSheet<int>(
    context,
    title: l.durationLabel,
    selected: current ?? 0,
    options: [
      Option(0, l.durationNone),
      for (final m in {15, 30, 45, 60, 90, 120, 180, ?current}.toList()..sort())
        Option(m, lengthText(l, m)),
    ],
  );
  if (choice == null) return (changed: false, value: current);
  return (changed: true, value: choice.value == 0 ? null : choice.value);
}

/// Asks how a task repeats. [due] is where weekly and longer rules start.
Future<Picked<Repeat>> pickRepeat(
  BuildContext context,
  Repeat? current,
  DateTime due,
) async {
  const none = 'none', custom = 'custom';
  final l = AppLocalizations.of(context);
  final rules = [
    const Repeat(unit: RepeatUnit.day),
    Repeat.workdays,
    const Repeat(unit: RepeatUnit.week),
    const Repeat(unit: RepeatUnit.month).startingOn(due),
    const Repeat(unit: RepeatUnit.year).startingOn(due),
  ];
  final choice = await showOptionsSheet<String>(
    context,
    title: l.repeatLabel,
    selected: current?.encode() ?? none,
    options: [
      Option(none, l.repeatNone),
      for (final r in rules) Option(r.encode(), repeatText(context, r)),
      if (current != null && !rules.contains(current))
        Option(current.encode(), repeatText(context, current)),
      Option(custom, l.repeatCustom),
    ],
  );
  if (choice == null) return (changed: false, value: current);
  if (choice.value == none) return (changed: true, value: null);
  if (choice.value != custom) {
    return (changed: true, value: Repeat.tryDecode(choice.value));
  }
  if (!context.mounted) return (changed: false, value: current);
  final rule = await showRodSheet<Repeat>(
    context,
    title: l.repeatLabel,
    builder: (_) =>
        _RepeatForm(initial: current ?? const Repeat(unit: RepeatUnit.week)),
  );
  return rule == null
      ? (changed: false, value: current)
      : (changed: true, value: rule);
}

class _RepeatForm extends StatefulWidget {
  const _RepeatForm({required this.initial});
  final Repeat initial;

  @override
  State<_RepeatForm> createState() => _RepeatFormState();
}

class _RepeatFormState extends State<_RepeatForm> {
  late Repeat _rule = widget.initial;

  void _set(Repeat r) => setState(() => _rule = r);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final units = {
      RepeatUnit.day: l.unitDay,
      RepeatUnit.week: l.unitWeek,
      RepeatUnit.month: l.unitMonth,
      RepeatUnit.year: l.unitYear,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l.repeatLess,
              onPressed: _rule.every > 1
                  ? () => _set(_rule.copyWith(every: _rule.every - 1))
                  : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  repeatText(context, _rule.copyWith(afterDone: false)),
                  textAlign: TextAlign.center,
                  style: context.text.titleSmall,
                ),
              ),
            ),
            IconButton(
              tooltip: l.repeatMore,
              onPressed: _rule.every < 99
                  ? () => _set(_rule.copyWith(every: _rule.every + 1))
                  : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        Wrap(
          spacing: RodSpace.sm,
          alignment: WrapAlignment.center,
          children: [
            for (final MapEntry(key: unit, value: name) in units.entries)
              RodChip(
                label: name,
                selected: _rule.unit == unit,
                onTap: () => _set(
                  _rule.copyWith(
                    unit: unit,
                    weekdays: const {},
                    monthDay: () => null,
                  ),
                ),
              ),
          ],
        ),
        if (_rule.unit == RepeatUnit.week)
          Wrap(
            spacing: RodSpace.sm,
            alignment: WrapAlignment.center,
            children: [
              for (var d = 1; d <= 7; d++)
                RodChip(
                  label: weekdayText(context, d),
                  selected: _rule.weekdays.contains(d),
                  onTap: () => _set(
                    _rule.copyWith(
                      weekdays: _rule.weekdays.contains(d)
                          ? _rule.weekdays.difference({d})
                          : {..._rule.weekdays, d},
                    ),
                  ),
                ),
            ],
          ),
        MergeSemantics(
          child: ValueRow(
            icon: Icons.event_repeat_rounded,
            label: l.repeatFromDoneLabel,
            onTap: () => _set(_rule.copyWith(afterDone: !_rule.afterDone)),
            trailing: Switch(
              value: _rule.afterDone,
              onChanged: (v) => _set(_rule.copyWith(afterDone: v)),
            ),
          ),
        ),
        const SizedBox(height: RodSpace.lg),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_rule),
          child: Text(l.saveAction),
        ),
      ],
    );
  }
}

/// Choose reminders; every tap calls [onChanged] at once.
Future<void> showReminderPicker(
  BuildContext context, {
  required Set<int> selected,
  required ValueChanged<Set<int>> onChanged,
}) {
  final l = AppLocalizations.of(context);
  var now = selected;
  return showRodSheet<void>(
    context,
    title: l.remindersLabel,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final before in {
            0,
            5,
            10,
            30,
            60,
            1440,
            ...selected,
          }.toList()..sort())
            ListTile(
              title: Text(
                reminderText(l, before),
                style: context.text.bodyLarge,
              ),
              trailing: now.contains(before)
                  ? Icon(Icons.check_rounded, color: context.rod.icon)
                  : null,
              selected: now.contains(before),
              minTileHeight: 52,
              onTap: () {
                setState(
                  () => now = now.contains(before)
                      ? now.difference({before})
                      : {...now, before},
                );
                onChanged(now);
              },
            ),
          const SizedBox(height: RodSpace.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.doneAction),
          ),
        ],
      ),
    ),
  );
}

/// Asks for notification permission and explains when it is missing.
Future<void> allowReminders(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final off = AppLocalizations.of(context).remindersOff;
  bool allowed;
  try {
    allowed = await context.read<ReminderScheduler>().requestPermission();
  } catch (_) {
    allowed = false;
  }
  if (!allowed) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(off)));
  }
}

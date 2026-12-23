import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../tasks/quick_add_sheet.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/glass.dart';
import '../widgets/page_header.dart';

/// A month with a dot per open task, and the tasks of the chosen day.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TaskActions<CalendarScreen> {
  late DateTime _day = vm.today;
  late DateTime _month = DateTime(_day.year, _day.month);

  void _turn(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final byDay = vm.tasksByDay;
    final here = byDay[_day] ?? const <Task>[];
    final locale = Localizations.localeOf(context).toLanguageTag();
    final c = context.rod;
    return DetailScaffold(
      title: l10n.calendarTitle,
      action: IconButton(
        tooltip: l10n.dueToday,
        icon: Icon(Icons.today_outlined, color: c.icon),
        onPressed: () => setState(() {
          _day = vm.today;
          _month = DateTime(_day.year, _day.month);
        }),
      ),
      bottom: selectionBar(),
      onAdd: () => showQuickAddSheet(context, date: _day),
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.previousMonth,
                onPressed: () => _turn(-1),
                icon: Icon(Icons.chevron_left_rounded, color: c.icon),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    DateFormat.yMMMM(locale).format(_month),
                    textAlign: TextAlign.center,
                    style: context.text.titleLarge,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.nextMonth,
                onPressed: () => _turn(1),
                icon: Icon(Icons.chevron_right_rounded, color: c.icon),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: GestureDetector(
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() > 200) _turn(v < 0 ? 1 : -1);
            },
            child: _Month(
              month: _month,
              selected: _day,
              today: vm.today,
              openOn: (day) =>
                  (byDay[day] ?? const []).where((t) => !t.done).length,
              onSelect: (day) => setState(() => _day = day),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        SliverToBoxAdapter(child: Overline(longDate(context, _day))),
        if (here.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(RodSpace.lg),
              child: Text(
                l10n.calendarEmpty,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium!.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        SliverList.list(children: taskRows(here)),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({
    required this.month,
    required this.selected,
    required this.today,
    required this.openOn,
    required this.onSelect,
  });

  final DateTime month, selected, today;
  final int Function(DateTime day) openOn;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final material = MaterialLocalizations.of(context);
    // 0 = Sunday, in the week order of the user's region.
    final first = material.firstDayOfWeekIndex;
    final lead = (month.weekday % 7 - first) % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final weeks = ((lead + days) / 7).ceil();
    return Glass(
      radius: RodRadius.xxl,
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: RodSpace.md),
                      child: Text(
                        material.narrowWeekdays[(first + i) % 7],
                        textAlign: TextAlign.center,
                        style: context.text.labelMedium!.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: switch (week * 7 + i - lead + 1) {
                      final n when n < 1 || n > days => const SizedBox(),
                      final n => _cell(
                        context,
                        DateTime(month.year, month.month, n),
                      ),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime day) {
    final c = context.rod;
    final open = openOn(day);
    final isSelected = day == selected, isToday = day == today;
    final fg = isSelected ? c.onAccent : c.textPrimary;
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${longDate(context, day)}, '
          '${AppLocalizations.of(context).taskCount(open)}',
      excludeSemantics: true,
      onTap: () => onSelect(day),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(RodRadius.md),
          onTap: () => onSelect(day),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: isSelected ? c.accent : null,
              borderRadius: BorderRadius.circular(RodRadius.md),
              border: isToday && !isSelected
                  ? Border.all(color: c.accent, width: 1.5)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${day.day}',
                  style:
                      (isToday
                              ? context.text.titleSmall
                              : context.text.bodyMedium)!
                          .copyWith(color: fg),
                ),
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < open.clamp(0, 3); i++)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: isSelected ? c.onAccent : c.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

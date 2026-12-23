import 'dart:math' show max;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/extras.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../core/schedule_text.dart';
import '../settings/settings_controller.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/glass.dart';
import '../widgets/options_sheet.dart';
import '../widgets/page_header.dart';
import '../widgets/status_views.dart';

/// Daily goal, the last seven days, and what was completed when.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with TaskActions<ProgressScreen> {
  /// Enough to look back without building thousands of rows.
  static const _shown = 200;

  Future<void> _pickGoal() async {
    final settings = context.read<SettingsController>();
    final choice = await showOptionsSheet<int>(
      context,
      title: l10n.goalLabel,
      selected: settings.goal,
      options: [
        Option(0, l10n.goalOff),
        for (final n in {
          1,
          2,
          3,
          5,
          8,
          10,
          15,
          20,
          settings.goal,
        }.toList()..sort())
          if (n > 0) Option(n, l10n.taskCount(n)),
      ],
    );
    if (choice != null) await settings.setGoal(choice.value);
  }

  Future<void> _clear() async {
    final undo = await vm.clearHistory();
    if (undo != null && mounted) {
      snack(l10n.historyCleared, undo: () => vm.undo(undo));
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final goal = context.watch<SettingsController>().goal;
    final progress = vm.progress(goal);
    final history = vm.history.take(_shown).toList();
    final byDay = <DateTime, List<Completion>>{};
    for (final c in history) {
      byDay.putIfAbsent(dateOnly(c.at.toLocal()), () => []).add(c);
    }
    return DetailScaffold(
      title: l10n.progressTitle,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: l10n.doneToday(progress.today),
                subtitle: goal == 0
                    ? l10n.goalOff
                    : l10n.streakDays(progress.streak),
                progress: goal == 0 ? null : (progress.today, goal),
              ),
              const SizedBox(height: RodSpace.lg),
              Overline(l10n.last7Days),
              _WeekChart(progress: progress),
              const SizedBox(height: RodSpace.lg),
              RowGroup(
                children: [
                  ValueRow(
                    icon: Icons.track_changes_rounded,
                    label: l10n.goalLabel,
                    value: goal == 0 ? l10n.goalOff : l10n.taskCount(goal),
                    onTap: _pickGoal,
                  ),
                ],
              ),
              const SizedBox(height: RodSpace.lg),
              Overline(
                l10n.historyTitle,
                trailing: history.isEmpty
                    ? null
                    : TextButton(
                        onPressed: _clear,
                        child: Text(l10n.clearHistory),
                      ),
              ),
            ],
          ),
        ),
        if (history.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.history_rounded,
              title: l10n.historyEmptyTitle,
              body: l10n.historyEmptyBody,
            ),
          ),
        for (final MapEntry(key: day, value: done) in byDay.entries) ...[
          SliverToBoxAdapter(child: Overline(dayLabel(context, day, vm.today))),
          SliverToBoxAdapter(
            child: RowGroup(
              children: [
                for (final c in done)
                  ValueRow(
                    icon: Icons.check_rounded,
                    label: c.title,
                    value: timeText(
                      context,
                      c.at.toLocal().hour * 60 + c.at.toLocal().minute,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Seven bars with their numbers, and a line at the goal.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.progress});

  final Progress progress;
  static const _height = 112.0;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final week = progress.week;
    final goal = progress.goal;
    final top = week.fold(max(goal, 1), (m, d) => max(m, d.$2));
    final locale = Localizations.localeOf(context).toLanguageTag();
    final letters = MaterialLocalizations.of(context).narrowWeekdays;
    final small = context.text.labelMedium!.copyWith(color: c.textSecondary);
    // Room for the number above the tallest bar.
    final number = MediaQuery.textScalerOf(context).scale(20);

    return Glass(
      radius: RodRadius.xxl,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          SizedBox(
            height: _height + number,
            child: Stack(
              children: [
                if (goal > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: _height * goal / top,
                    child: Container(height: 1, color: c.ring),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (day, count) in week)
                      Expanded(
                        child: Semantics(
                          label:
                              '${DateFormat.EEEE(locale).format(day)}: '
                              '$count',
                          excludeSemantics: true,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '$count',
                                style: small.copyWith(color: c.textPrimary),
                              ),
                              Container(
                                width: 20,
                                height: _height * count / top,
                                decoration: BoxDecoration(
                                  color: c.accent,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 1, color: c.track),
          const SizedBox(height: RodSpace.xs),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final (day, _) in week)
                  Expanded(
                    child: Text(
                      letters[day.weekday % 7],
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                  ),
              ],
            ),
          ),
          if (goal > 0) ...[
            const SizedBox(height: RodSpace.sm),
            Text(AppLocalizations.of(context).goalLine(goal), style: small),
          ],
        ],
      ),
    );
  }
}

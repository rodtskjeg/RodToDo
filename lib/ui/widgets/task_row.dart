import 'package:material_ui/material_ui.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../core/dates.dart';
import '../core/schedule_text.dart';
import '../tasks/pickers.dart' show priorityName;
import '../theme/rod_colors.dart';
import 'glass.dart';
import 'rod_checkbox.dart';

/// One task in a list. Open: checkbox, title, meta line. Done: filled
/// check and struck-through title.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.today,
    required this.onToggle,
    this.subtasks = (0, 0),
    this.labels = const [],
    this.onTap,
    this.onLongPress,
    this.selected,
  });

  final Task task;
  final DateTime today;
  final VoidCallback onToggle;

  /// Done and total number of sub-tasks.
  final (int, int) subtasks;
  final List<String> labels;
  final VoidCallback? onTap;

  /// Receives the row's position on screen, to place the menu.
  final ValueChanged<Rect>? onLongPress;

  /// Set while the user selects tasks; the check box then selects the task
  /// instead of completing it.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    final picked = selected;
    final Widget checkbox = picked != null
        ? Semantics(
            label: l.selectNamed(task.title),
            checked: picked,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: 48,
                // A square, so it does not look like completing the task.
                child: Icon(
                  picked
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: picked ? c.accent : c.icon,
                ),
              ),
            ),
          )
        : RodCheckbox(
            value: task.done,
            onChanged: onToggle,
            semanticLabel: task.done
                ? l.markOpen(task.title)
                : l.markDone(task.title),
          );

    final Widget content;
    if (task.done) {
      content = Text(
        task.title,
        style: context.text.bodyMedium!.copyWith(
          color: c.textMuted,
          decoration: TextDecoration.lineThrough,
          decorationColor: c.textMuted,
        ),
      );
    } else {
      final meta = _meta(context, c, l);
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title, style: context.text.titleSmall),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 3),
            Wrap(spacing: 10, runSpacing: 2, children: meta),
          ],
        ],
      );
    }

    return Glass(
      level: task.done ? GlassLevel.muted : GlassLevel.surface,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(RodRadius.xl),
          onTap: onTap,
          onLongPress: onLongPress == null
              ? null
              : () {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null) return;
                  onLongPress!(box.localToGlobal(Offset.zero) & box.size);
                },
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              RodSpace.xs,
              task.done ? RodSpace.xs : RodSpace.sm,
              14,
              task.done ? RodSpace.xs : RodSpace.sm,
            ),
            child: Row(
              children: [
                checkbox,
                const SizedBox(width: RodSpace.xs),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _meta(BuildContext context, RodColors c, AppLocalizations l) {
    final due = task.dueDate;
    final out = <Widget>[];
    if (due != null) {
      final start = task.dueTime, length = task.duration;
      final label = [
        dayLabel(context, due, today),
        if (start != null)
          length == null
              ? timeText(context, start)
              : '${timeText(context, start)}–${timeText(context, start + length)}',
      ].join(' ');
      if (daysBetween(today, due) < 0) {
        out.add(
          _MetaItem(
            icon: Icons.schedule_rounded,
            color: c.danger,
            text: l.overdueLabel(label),
            style: context.text.labelMedium!.copyWith(color: c.danger),
          ),
        );
      } else {
        out.add(
          _MetaItem(
            icon: Icons.event_outlined,
            color: c.icon,
            text: label,
            style: context.text.bodySmall!.copyWith(color: c.textSecondary),
          ),
        );
      }
    }
    final repeat = task.repeat, deadline = task.deadline;
    if (repeat != null) {
      out.add(
        _MetaItem(
          icon: Icons.repeat_rounded,
          color: c.icon,
          text: repeatText(context, repeat),
          style: context.text.bodySmall!.copyWith(color: c.textSecondary),
        ),
      );
    }
    if (deadline != null) {
      final late = daysBetween(today, deadline) < 0;
      out.add(
        _MetaItem(
          icon: Icons.hourglass_bottom_rounded,
          color: late ? c.danger : c.icon,
          text: l.deadlineBy(dayLabel(context, deadline, today)),
          style: late
              ? context.text.labelMedium!.copyWith(color: c.danger)
              : context.text.bodySmall!.copyWith(color: c.textSecondary),
        ),
      );
    }
    if (task.priority != Priority.none) {
      out.add(
        _MetaItem(
          icon: Icons.flag_outlined,
          color: c.icon,
          text: priorityName(l, task.priority),
          style: context.text.labelMedium,
        ),
      );
    }
    final (done, total) = subtasks;
    final quiet = context.text.bodySmall!.copyWith(color: c.textSecondary);
    if (total > 0) {
      out.add(
        _MetaItem(
          icon: Icons.account_tree_outlined,
          color: c.icon,
          text: l.subtaskProgress(done, total),
          style: quiet,
        ),
      );
    }
    for (final label in labels) {
      out.add(
        _MetaItem(
          icon: Icons.sell_outlined,
          color: c.icon,
          text: label,
          style: quiet,
        ),
      );
    }
    return out;
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.color,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final Color color;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

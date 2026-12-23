import 'dart:math' show min;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/task.dart';
import '../theme/rod_colors.dart';
import '../widgets/glass.dart';

class BoardColumn {
  const BoardColumn({
    required this.title,
    required this.tasks,
    this.menu,
    this.onDrop,
  });

  final String title;
  final List<Task> tasks;
  final Widget? menu;

  /// Called with a task from another column. Null: nothing can be dropped.
  final ValueChanged<Task>? onDrop;
}

/// Columns side by side. Press and hold a task to drag it to another column;
/// release it without moving to open its menu.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.columns,
    required this.card,
    required this.onMenu,
    this.canDrag = true,
  });

  final List<BoardColumn> columns;

  /// Builds a task; `dragged` is the copy under the finger.
  final Widget Function(Task task, {required bool dragged}) card;
  final ValueChanged<Task> onMenu;
  final bool canDrag;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> {
  final _scroll = ScrollController();
  double _moved = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls on by a column while a task is held near the edge.
  void _follow(DragUpdateDetails d, double column) {
    _moved += d.delta.distance;
    if (!_scroll.hasClients || _scroll.position.isScrollingNotifier.value) {
      return;
    }
    final x = d.globalPosition.dx;
    final step = x > MediaQuery.sizeOf(context).width - 40
        ? column
        : (x < 40 ? -column : 0);
    final target = (_scroll.offset + step).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (target != _scroll.offset) {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Leaves part of the next column visible.
    final width = min(MediaQuery.sizeOf(context).width - 84, 320.0);

    Widget draggable(Task t) => LongPressDraggable<Task>(
      data: t,
      onDragStarted: () {
        HapticFeedback.mediumImpact();
        _moved = 0;
      },
      onDragUpdate: (d) => _follow(d, width + RodSpace.md),
      onDraggableCanceled: (_, _) {
        if (_moved >= 10) return;
        // The card itself is only back after this frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onMenu(t);
        });
      },
      feedback: SizedBox(
        width: width - 16,
        child: Material(
          type: MaterialType.transparency,
          child: widget.card(t, dragged: true),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: widget.card(t, dragged: true),
      ),
      child: widget.card(t, dragged: false),
    );

    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final column in widget.columns)
            Padding(
              padding: const EdgeInsets.only(right: RodSpace.md),
              child: DragTarget<Task>(
                onWillAcceptWithDetails: (d) =>
                    column.onDrop != null &&
                    !column.tasks.any((t) => t.id == d.data.id),
                onAcceptWithDetails: (d) => column.onDrop!(d.data),
                builder: (context, over, _) => Container(
                  width: width,
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(RodRadius.xxl),
                    border: Border.all(
                      width: 2,
                      color: over.isEmpty
                          ? Colors.transparent
                          : context.rod.accent,
                    ),
                  ),
                  child: Glass(
                    level: GlassLevel.muted,
                    radius: RodRadius.xxl,
                    padding: const EdgeInsets.all(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 260),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const SizedBox(width: RodSpace.sm, height: 48),
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    '${column.title} · ${column.tasks.length}',
                                    style: context.text.titleSmall,
                                  ),
                                ),
                              ),
                              ?column.menu,
                            ],
                          ),
                          for (final t in column.tasks)
                            KeyedSubtree(
                              key: ValueKey(t.id),
                              child: widget.canDrag
                                  ? draggable(t)
                                  : widget.card(t, dragged: false),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

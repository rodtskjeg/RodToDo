import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import 'task_list_view_model.dart';

Future<void> showQuickAddSheet(BuildContext context) {
  final vm = context.read<TaskListViewModel>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: context.rod.scrim,
    builder:
        (_) => ChangeNotifierProvider.value(
          value: vm,
          child: const QuickAddSheet(),
        ),
  );
}

/// Bottom sheet for a new task. Rises with the keyboard; Enter saves.
class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    final added = await context.read<TaskListViewModel>().add(
      TaskDraft(title: _controller.text),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (added) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.glassStrong, c.bgBase),
          border: Border(top: BorderSide(color: c.borderGlass)),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(RodRadius.sheet),
          ),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              offset: const Offset(0, -6),
              blurRadius: 30,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: c.track,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: RodSpace.lg),
                Text(l.newTaskTitle, style: context.text.titleLarge),
                const SizedBox(height: RodSpace.lg),
                Text(
                  l.taskFieldLabel,
                  style: context.text.labelMedium!.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: RodSpace.xs),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 500,
                  buildCounter:
                      (
                        _, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(hintText: l.addTaskPlaceholder),
                ),
                const SizedBox(height: RodSpace.lg),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(l.addTaskAction),
                ),
                const SizedBox(height: RodSpace.sm),
                Text(
                  l.quickAddHint,
                  style: context.text.bodySmall!.copyWith(
                    color: c.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

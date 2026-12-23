import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/extras.dart';
import '../tasks/task_actions.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/page_header.dart';
import 'list_screen.dart';

/// Lists to start from: the user's own and three that come with the app.
class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen>
    with TaskActions<TemplatesScreen> {
  Future<void> _use(ListTemplate template) async {
    final list = await vm.useTemplate(template);
    if (list == null || !mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ListScreen(listId: list.id)),
    );
  }

  Future<void> _delete(ListTemplate template) async {
    final undo = await vm.deleteTemplate(template);
    if (undo != null && mounted) {
      snack(l10n.deletedNamed(template.name), undo: () => vm.undo(undo));
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<TaskListViewModel>();
    final own = vm.templates;
    ListTemplate builtIn(String name, String content) =>
        ListTemplate(id: 0, name: name, content: content);
    return DetailScaffold(
      title: l10n.templatesTitle,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: l10n.templatesTitle,
                subtitle: l10n.templatesSubtitle,
              ),
              const SizedBox(height: RodSpace.lg),
              if (own.isNotEmpty) ...[
                Overline(l10n.ownTemplates),
                RowGroup(
                  children: [
                    for (final t in own)
                      ValueRow(
                        key: ValueKey(t.id),
                        icon: Icons.dashboard_customize_outlined,
                        label: t.name,
                        onTap: () => _use(t),
                        trailing: IconButton(
                          tooltip: l10n.deleteTemplate(t.name),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: context.rod.icon,
                          ),
                          onPressed: () => _delete(t),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: RodSpace.sm),
              ],
              Overline(l10n.builtInTemplates),
              RowGroup(
                children: [
                  for (final (icon, t) in [
                    (
                      Icons.luggage_outlined,
                      builtIn(l10n.templateTrip, l10n.templateTripTasks),
                    ),
                    (
                      Icons.celebration_outlined,
                      builtIn(l10n.templateEvent, l10n.templateEventTasks),
                    ),
                    (
                      Icons.event_repeat_rounded,
                      builtIn(l10n.templateReview, l10n.templateReviewTasks),
                    ),
                  ])
                    ValueRow(icon: icon, label: t.name, onTap: () => _use(t)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

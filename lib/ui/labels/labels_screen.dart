import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/list_row.dart';
import '../widgets/page_header.dart';
import '../widgets/rod_sheet.dart';
import '../widgets/status_views.dart';
import 'label_screen.dart';

/// All labels with their number of open tasks.
class LabelsScreen extends StatelessWidget {
  const LabelsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<TaskListViewModel>();
    final name = await showNameSheet(
      context,
      title: l.newLabel,
      maxLength: 60,
      check: (name) => vm.labelNameTaken(name) ? l.labelTaken : null,
    );
    if (name != null) await vm.createLabel(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TaskListViewModel>();
    final labels = vm.labels;
    return DetailScaffold(
      title: l.labelsTitle,
      action: IconButton(
        tooltip: l.newLabel,
        onPressed: () => _create(context),
        icon: Icon(Icons.add_rounded, color: context.rod.icon),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: l.labelsTitle,
            subtitle: l.labelsSubtitle(labels.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        SliverToBoxAdapter(
          child: labels.isEmpty
              ? EmptyState(title: l.emptyLabelsTitle, body: l.emptyLabelsBody)
              : RowGroup(
                  children: [
                    for (final label in labels)
                      ListRow(
                        icon: Icons.sell_outlined,
                        name: label.name,
                        count: vm.tasksWithLabel(label.id).length,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LabelScreen(labelId: label.id),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

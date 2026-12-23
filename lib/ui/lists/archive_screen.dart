import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/detail_scaffold.dart';
import '../widgets/list_row.dart';
import '../widgets/page_header.dart';
import '../widgets/status_views.dart';
import 'list_screen.dart';

/// Archived lists, each with a Restore button.
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TaskListViewModel>();
    final lists = vm.archivedLists;
    return DetailScaffold(
      title: l.archiveTitle,
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: l.archiveTitle,
            subtitle: l.archiveSubtitle(lists.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: RodSpace.lg)),
        if (lists.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              title: l.emptyArchiveTitle,
              body: l.emptyArchiveBody,
            ),
          ),
        SliverList.separated(
          itemCount: lists.length,
          separatorBuilder: (_, _) => const SizedBox(height: RodSpace.lg),
          itemBuilder: (context, i) {
            final list = lists[i];
            return RowGroup(
              children: [
                ListRow(
                  dot: context.listColor(list.color),
                  name: list.name,
                  count: vm.contentsOf(list).tasks,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListScreen(listId: list.id),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        if (await vm.restoreList(list) == null) return;
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(l.restored(list.name))),
                          );
                      },
                      child: Text(l.restoreAction),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

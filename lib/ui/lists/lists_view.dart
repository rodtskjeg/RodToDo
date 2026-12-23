import 'package:material_ui/material_ui.dart';

import '../../app_config.dart';
import '../../l10n/app_localizations.dart';
import '../find/search_screen.dart';
import '../labels/labels_screen.dart';
import '../tasks/task_list_view_model.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/list_row.dart';
import '../widgets/page_header.dart';
import 'all_tasks_screen.dart';
import 'archive_screen.dart';
import 'list_editor_sheet.dart';
import 'list_screen.dart';
import 'templates_screen.dart';

/// Content of the Lists tab: built-in views, the user's lists, the archive.
class ListsView extends StatelessWidget {
  const ListsView({super.key, required this.vm});

  final TaskListViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tree = vm.listTree;
    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowGroup(
          children: [
            ListRow(
              icon: Icons.inbox_outlined,
              name: l.inbox,
              count: vm.openCount(null),
              onTap: () => open(const ListScreen(listId: null)),
            ),
            ListRow(
              icon: Icons.format_list_bulleted_rounded,
              name: l.allTasksTitle,
              count: vm.openTasks.length,
              onTap: () => open(const AllTasksScreen()),
            ),
          ],
        ),
        const SizedBox(height: RodSpace.sm),
        Overline(
          l.myListsSection,
          trailing: TextButton.icon(
            onPressed: () => showListEditor(context),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l.newList),
          ),
        ),
        if (tree.isNotEmpty)
          RowGroup(
            children: [
              for (final (:list, :depth) in tree)
                ListRow(
                  key: ValueKey(list.id),
                  dot: context.listColor(list.color),
                  name: list.name,
                  depth: depth,
                  favourite: list.favourite,
                  count: vm.openCount(list.id),
                  onTap: () => open(ListScreen(listId: list.id)),
                ),
            ],
          ),
        if (vm.filters.isNotEmpty) ...[
          const SizedBox(height: RodSpace.sm),
          Overline(l.filtersSection),
          RowGroup(
            children: [
              for (final f in vm.filters)
                ListRow(
                  key: ValueKey('filter-${f.id}'),
                  icon: Icons.filter_alt_outlined,
                  name: f.name,
                  count: vm.search(f.query).length,
                  onTap: () => open(SearchScreen(filterId: f.id)),
                ),
            ],
          ),
        ],
        const SizedBox(height: RodSpace.sm),
        Overline(l.moreSection),
        RowGroup(
          children: [
            if (context.config.labels || vm.labels.isNotEmpty)
              ListRow(
                icon: Icons.sell_outlined,
                name: l.labelsTitle,
                count: vm.labels.length,
                onTap: () => open(const LabelsScreen()),
              ),
            if (context.config.templates || vm.templates.isNotEmpty)
              ListRow(
                icon: Icons.dashboard_customize_outlined,
                name: l.templatesTitle,
                onTap: () => open(const TemplatesScreen()),
              ),
            ListRow(
              icon: Icons.archive_outlined,
              name: l.archiveTitle,
              count: vm.archivedLists.length,
              onTap: () => open(const ArchiveScreen()),
            ),
          ],
        ),
      ],
    );
  }
}

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/app_files.dart';
import '../../domain/extras.dart';
import '../../domain/task.dart';
import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import '../widgets/detail_bar.dart';
import '../widgets/page_header.dart';
import '../widgets/rod_sheet.dart';
import 'task_list_view_model.dart';

/// Comments and files of one task.
class CommentsSection extends StatelessWidget {
  const CommentsSection({super.key, required this.task, required this.snack});

  final Task task;
  final void Function(String text, {VoidCallback? undo}) snack;

  Future<void> _write(BuildContext context) async {
    final vm = context.read<TaskListViewModel>();
    final text = await showNameSheet(
      context,
      title: AppLocalizations.of(context).addComment,
      label: AppLocalizations.of(context).commentLabel,
      maxLength: 2000,
      maxLines: 5,
    );
    if (text != null) await vm.addComment(task, text: text);
  }

  Future<void> _attach(BuildContext context, AppFiles files) async {
    final vm = context.read<TaskListViewModel>();
    final failed = AppLocalizations.of(context).attachFailed;
    try {
      for (final f in await FilePicker.pickFiles()) {
        final path = f.path;
        if (path == null || path.isEmpty) {
          snack(failed);
          continue;
        }
        final stored = await files.attach(path);
        await vm.addComment(task, file: stored, fileName: f.name);
      }
    } catch (_) {
      snack(failed);
    }
  }

  Future<void> _delete(BuildContext context, Comment comment) async {
    final vm = context.read<TaskListViewModel>();
    final deleted = AppLocalizations.of(context).commentDeleted;
    final undo = await vm.deleteComment(comment);
    if (undo != null) snack(deleted, undo: () => vm.undo(undo));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.rod;
    final files = context.read<AppFiles?>();
    final comments = context.watch<TaskListViewModel>().commentsOf(task.id);
    final time = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: RodSpace.sm),
        Overline(l.commentsTitle),
        RowGroup(
          children: [
            for (final x in comments)
              Padding(
                key: ValueKey(x.id),
                padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (x.file != null)
                              _Attachment(comment: x, snack: snack),
                            if (x.text.isNotEmpty)
                              SelectableText(
                                x.text,
                                style: context.text.bodyMedium,
                              ),
                            Text(
                              time.format(x.createdAt.toLocal()),
                              style: context.text.bodySmall!.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l.deleteComment,
                      onPressed: () => _delete(context, x),
                      icon: Icon(Icons.close_rounded, size: 20, color: c.icon),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Wrap(
                  children: [
                    TextButton(
                      onPressed: () => _write(context),
                      child: Text(l.addComment),
                    ),
                    if (files != null)
                      TextButton(
                        onPressed: () => _attach(context, files),
                        child: Text(l.attachFile),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Picture or file name; a tap offers to open or share it.
class _Attachment extends StatefulWidget {
  const _Attachment({required this.comment, required this.snack});

  final Comment comment;
  final void Function(String text, {VoidCallback? undo}) snack;

  @override
  State<_Attachment> createState() => _AttachmentState();
}

class _AttachmentState extends State<_Attachment> {
  late final Future<File?> _file =
      context.read<AppFiles?>()?.attachment(widget.comment.file!) ??
      Future.value();

  Future<void> _open(File? file) async {
    final l = AppLocalizations.of(context);
    if (file == null) return widget.snack(l.fileMissing);
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, name: widget.comment.fileName)],
        fileNameOverrides: [?widget.comment.fileName],
        sharePositionOrigin: box == null
            ? Rect.zero
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.comment.fileName ?? widget.comment.file!;
    return FutureBuilder<File?>(
      future: _file,
      builder: (context, state) {
        final file = state.data;
        return Semantics(
          button: true,
          child: InkWell(
            onTap: () => _open(file),
            borderRadius: BorderRadius.circular(RodRadius.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (file != null && widget.comment.isImage)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(RodRadius.md),
                      child: Image.file(
                        file,
                        height: 140,
                        cacheHeight: 420,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  Row(
                    children: [
                      Icon(
                        Icons.attach_file_rounded,
                        size: 18,
                        color: context.rod.icon,
                      ),
                      const SizedBox(width: RodSpace.xs),
                      Expanded(
                        child: Text(name, style: context.text.titleSmall),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';

/// Opens a bottom sheet with a form. It rises with the keyboard and scrolls
/// when the content is taller than the screen.
Future<T?> showRodSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final c = context.rod;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: c.scrim,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: Color.alphaBlend(c.glassStrong, c.bgBase),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.borderGlass),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(RodRadius.sheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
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
                Semantics(
                  header: true,
                  child: Text(title, style: context.text.titleLarge),
                ),
                const SizedBox(height: RodSpace.lg),
                builder(context),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Label above a form field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.only(bottom: RodSpace.xs, left: 2),
      child: Text(
        text,
        style: context.text.labelMedium!.copyWith(
          color: context.rod.textSecondary,
        ),
      ),
    ),
  );
}

/// Asks for one name. [check] returns an error text, or null when fine.
Future<String?> showNameSheet(
  BuildContext context, {
  required String title,
  String initial = '',
  int maxLength = 100,
  int maxLines = 1,
  String? label,
  String? Function(String name)? check,
}) => showRodSheet<String>(
  context,
  title: title,
  builder: (_) => _NameForm(
    initial: initial,
    maxLength: maxLength,
    maxLines: maxLines,
    label: label,
    check: check,
  ),
);

class _NameForm extends StatefulWidget {
  const _NameForm({
    required this.initial,
    required this.maxLength,
    required this.maxLines,
    required this.label,
    required this.check,
  });

  final String initial;
  final int maxLength, maxLines;
  final String? label;
  final String? Function(String name)? check;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final error = name.isEmpty
        ? AppLocalizations.of(context).nameRequired
        : widget.check?.call(name);
    if (error != null) {
      setState(() => _error = error);
    } else {
      Navigator.of(context).pop(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(widget.label ?? l.nameLabel),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: widget.maxLength,
          minLines: 1,
          maxLines: widget.maxLines,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: widget.maxLines == 1
              ? TextInputAction.done
              : TextInputAction.newline,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(errorText: _error, counterText: ''),
        ),
        const SizedBox(height: RodSpace.lg),
        FilledButton(onPressed: _submit, child: Text(l.saveAction)),
      ],
    );
  }
}

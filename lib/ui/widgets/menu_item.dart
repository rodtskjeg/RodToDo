import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// Menu entry with an icon; [danger] marks deleting.
PopupMenuItem<T> rodMenuItem<T>(
  BuildContext context,
  T value,
  IconData icon,
  String label, {
  bool danger = false,
}) {
  final c = context.rod;
  return PopupMenuItem(
    value: value,
    height: 48,
    child: Row(
      children: [
        Icon(icon, size: 20, color: danger ? c.danger : c.icon),
        const SizedBox(width: RodSpace.md),
        Flexible(
          child: Text(label, style: danger ? TextStyle(color: c.danger) : null),
        ),
      ],
    ),
  );
}

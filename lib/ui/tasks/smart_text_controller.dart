import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// Text field content with the recognised words marked.
class SmartTextController extends TextEditingController {
  /// Parts of the text as (start, end), in order.
  List<(int, int)> ranges = const [];

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final valid = ranges.isNotEmpty && ranges.last.$2 <= text.length;
    if (!valid) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final accent = context.rod.accent;
    // Underlined too, so it does not depend on colour alone.
    final marked = TextStyle(
      color: accent,
      decoration: TextDecoration.underline,
      decorationColor: accent,
    );
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in ranges) {
      if (start > at) spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(TextSpan(text: text.substring(start, end), style: marked));
      at = end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(style: style, children: spans);
  }
}

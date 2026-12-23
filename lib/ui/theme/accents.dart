import 'package:flutter/widgets.dart';

/// Accent colours to choose in the settings, as (light, dark) theme pairs.
/// Tests check that all of them are readable. Add your own here and its name
/// in `accentName` (settings_screen.dart).
const accents = <String, (Color, Color)>{
  'violet': (Color(0xFF6D3FD1), Color(0xFFC3ABFF)),
  'rose': (Color(0xFFB0245A), Color(0xFFFFA3BE)),
  'amber': (Color(0xFF875000), Color(0xFFF2C46D)),
  'teal': (Color(0xFF0B6A6E), Color(0xFF7CD8DC)),
  'slate': (Color(0xFF3F4B60), Color(0xFFC2CCDA)),
};

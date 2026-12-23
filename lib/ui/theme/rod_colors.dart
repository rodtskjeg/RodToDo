import 'package:material_ui/material_ui.dart';

import '../../domain/organise.dart' show ListColor;

/// Colour tokens from the Figma file "RodToDo v1" (collection "Color").
/// Light = Frost, Dark = Graphite.
@immutable
class RodColors extends ThemeExtension<RodColors> {
  const RodColors({
    required this.bgBase,
    required this.glow1,
    required this.glow2,
    required this.glow3,
    required this.glass,
    required this.glassMuted,
    required this.glassStrong,
    required this.segment,
    required this.selected,
    required this.scrim,
    required this.track,
    required this.borderGlass,
    required this.borderField,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.onAccent,
    required this.danger,
    required this.accent,
    required this.icon,
    required this.ring,
    required this.shadow,
  });

  static const light = RodColors(
    bgBase: Color(0xFFEEF2F7),
    glow1: Color(0xFFBCD0FF),
    glow2: Color(0xFFDCCFFF),
    glow3: Color(0xFFC6EDE0),
    glass: Color(0xA3FFFFFF),
    glassMuted: Color(0x6BFFFFFF),
    glassStrong: Color(0xCCFFFFFF),
    segment: Color(0x80FFFFFF),
    selected: Color(0xFFFFFFFF),
    scrim: Color(0x520F1115),
    track: Color(0x1A1B2230),
    borderGlass: Color(0xCCFFFFFF),
    borderField: Color(0xFF8A93A5),
    textPrimary: Color(0xFF1B2230),
    textSecondary: Color(0xFF4A5263),
    textMuted: Color(0xFF5B6475),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB42318),
    accent: Color(0xFF2F5BEA),
    icon: Color(0xFF3A4252),
    ring: Color(0xFF8A93A5),
    shadow: Color(0x121E2D50),
  );

  static const dark = RodColors(
    bgBase: Color(0xFF0F1115),
    glow1: Color(0xFF27406E),
    glow2: Color(0xFF1F5A4C),
    glow3: Color(0xFF45305F),
    glass: Color(0xB81E222A),
    glassMuted: Color(0x801E222A),
    glassStrong: Color(0xE0242932),
    segment: Color(0x991E222A),
    selected: Color(0x24FFFFFF),
    scrim: Color(0x8C000000),
    track: Color(0x1FFFFFFF),
    borderGlass: Color(0x14FFFFFF),
    borderField: Color(0xFF8C95A4),
    textPrimary: Color(0xFFEEF1F5),
    textSecondary: Color(0xFFB4BCC8),
    textMuted: Color(0xFFA5ADBA),
    onAccent: Color(0xFF0F1115),
    danger: Color(0xFFFF9A8B),
    accent: Color(0xFF7FD6B5),
    icon: Color(0xFFC9D0DB),
    ring: Color(0xFF8C95A4),
    shadow: Color(0x59000000),
  );

  final Color bgBase, glow1, glow2, glow3;
  final Color glass, glassMuted, glassStrong, segment, selected, scrim, track;
  final Color borderGlass, borderField;
  final Color textPrimary, textSecondary, textMuted, onAccent;
  final Color danger, accent, icon, ring, shadow;

  List<Color> get _all => [
    bgBase, glow1, glow2, glow3, glass, glassMuted, glassStrong, segment, //
    selected, scrim, track, borderGlass, borderField, textPrimary, //
    textSecondary, textMuted, onAccent, danger, accent, icon, ring, shadow,
  ];

  static RodColors _fromList(List<Color> c) => RodColors(
    bgBase: c[0],
    glow1: c[1],
    glow2: c[2],
    glow3: c[3],
    glass: c[4],
    glassMuted: c[5],
    glassStrong: c[6],
    segment: c[7],
    selected: c[8],
    scrim: c[9],
    track: c[10],
    borderGlass: c[11],
    borderField: c[12],
    textPrimary: c[13],
    textSecondary: c[14],
    textMuted: c[15],
    onAccent: c[16],
    danger: c[17],
    accent: c[18],
    icon: c[19],
    ring: c[20],
    shadow: c[21],
  );

  /// The same theme with another accent; text on it turns white or dark,
  /// whichever is easier to read.
  RodColors withAccent(Color color) {
    final l = color.computeLuminance();
    final onWhite = 1.05 / (l + 0.05);
    final onDark =
        (l + 0.05) / (RodColors.dark.onAccent.computeLuminance() + 0.05);
    final c = _all;
    c[16] = onWhite >= onDark
        ? RodColors.light.onAccent
        : RodColors.dark.onAccent;
    c[18] = color;
    return _fromList(c);
  }

  @override
  RodColors copyWith() => this;

  @override
  RodColors lerp(RodColors? other, double t) {
    if (other == null) return this;
    final a = _all, b = other._all;
    return _fromList([
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ]);
  }
}

/// Spacing and corner tokens (Figma collection "Layout").
abstract final class RodSpace {
  static const xxs = 4.0, xs = 6.0, sm = 8.0, md = 10.0, lg = 16.0;
  static const xl = 18.0, xxl = 20.0, xxxl = 24.0;
}

abstract final class RodRadius {
  static const sm = 9.0, md = 12.0, lg = 16.0, xl = 18.0, xxl = 22.0;
  static const xxxl = 26.0, sheet = 28.0;
}

/// List colours (Figma variables "list/*"): at least 3:1 on every surface.
const _listColors = {
  ListColor.blue: (light: Color(0xFF2F5BEA), dark: Color(0xFF8FB0FF)),
  ListColor.violet: (light: Color(0xFF7A4FD6), dark: Color(0xFFBFA2F5)),
  ListColor.mint: (light: Color(0xFF1F8A6B), dark: Color(0xFF7FD6B5)),
  ListColor.amber: (light: Color(0xFFA8690A), dark: Color(0xFFE9B765)),
  ListColor.rose: (light: Color(0xFFC23B6B), dark: Color(0xFFF59BBA)),
  ListColor.slate: (light: Color(0xFF5B6475), dark: Color(0xFFA5ADBA)),
};

extension RodThemeX on BuildContext {
  Color listColor(ListColor color) {
    final pair = _listColors[color]!;
    return Theme.of(this).brightness == Brightness.dark
        ? pair.dark
        : pair.light;
  }

  RodColors get rod => Theme.of(this).extension<RodColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

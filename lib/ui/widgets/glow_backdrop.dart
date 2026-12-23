import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

/// The soft coloured light behind every screen. Drawn as three radial
/// gradients, which looks like Figma's blurred circles without a blur pass.
class GlowBackdrop extends StatelessWidget {
  const GlowBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _GlowPainter(c.bgBase, [c.glow1, c.glow2, c.glow3]),
        size: Size.infinite,
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.base, this.glows);

  final Color base;
  final List<Color> glows;

  // Centre and radius on the 390 x 844 Figma frame.
  static const _spots = [
    (60.0, 90.0, 150.0),
    (370.0, 430.0, 130.0),
    (100.0, 664.0, 140.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final sx = size.width / 390, sy = size.height / 844;
    final scale = sx < sy ? sx : sy;
    for (var i = 0; i < _spots.length; i++) {
      final (x, y, r) = _spots[i];
      final center = Offset(x * sx, y * sy);
      final radius = (r + 64) * scale;
      final paint =
          Paint()
            ..shader = RadialGradient(
              // Peak 80 %: keeps secondary text above 4.5:1 on the brightest
              // spot of the glow in both themes.
              colors: [
                glows[i].withValues(alpha: 0.8),
                glows[i].withValues(alpha: 0.8),
                glows[i].withValues(alpha: 0),
              ],
              stops: const [0, 0.35, 1],
            ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.base != base || old.glows.toString() != glows.toString();
}

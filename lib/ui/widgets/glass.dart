import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';

enum GlassLevel { muted, surface, strong }

/// Matte glass surface: semi-opaque fill, thin light edge, soft shadow.
/// Set [blur] only on a few surfaces (bars, sheets): blur is expensive.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.level = GlassLevel.surface,
    this.radius = RodRadius.xl,
    this.blur = false,
    this.padding = EdgeInsets.zero,
    this.borderRadius,
  });

  final Widget child;
  final GlassLevel level;
  final double radius;
  final bool blur;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final br = borderRadius ?? BorderRadius.circular(radius);
    final fill = switch (level) {
      GlassLevel.muted => c.glassMuted,
      GlassLevel.surface => c.glass,
      GlassLevel.strong => c.glassStrong,
    };
    final shadows = switch (level) {
      GlassLevel.muted => const <BoxShadow>[],
      GlassLevel.surface => [
        BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 20),
      ],
      GlassLevel.strong => [
        BoxShadow(color: c.shadow, offset: const Offset(0, 10), blurRadius: 30),
      ],
    };
    Widget body = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: br,
        border: Border.all(color: c.borderGlass),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (blur) {
      final sigma = level == GlassLevel.strong ? 12.0 : 10.0;
      body = ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: body,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: br, boxShadow: shadows),
      child: body,
    );
  }
}

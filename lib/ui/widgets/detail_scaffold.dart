import 'package:material_ui/material_ui.dart';

import '../theme/rod_colors.dart';
import 'detail_bar.dart';
import 'glow_backdrop.dart';
import 'quick_add_bar.dart';

/// Sub-screen with the glow, a floating bar and, if [onAdd] is set, the
/// quick-add bar.
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.action,
    this.onAdd,
    this.addHint,
  });

  final String title;
  final List<Widget> slivers;
  final Widget? action;
  final VoidCallback? onAdd;
  final String? addHint;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: GlowBackdrop()),
          Positioned.fill(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    padding.top + 8 + 60 + RodSpace.lg,
                    18,
                    padding.bottom + (onAdd == null ? 24 : 120),
                  ),
                  sliver: SliverMainAxisGroup(slivers: slivers),
                ),
              ],
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            top: padding.top + 8,
            child: DetailBar(title: title, action: action),
          ),
          if (onAdd != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: padding.bottom + 16,
              child: QuickAddBar(onTap: onAdd!, hint: addHint),
            ),
        ],
      ),
    );
  }
}

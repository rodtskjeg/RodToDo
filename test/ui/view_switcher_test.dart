import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:to_do_app/ui/theme/app_theme.dart';
import 'package:to_do_app/ui/widgets/view_switcher.dart';

void main() {
  testWidgets('labels stop growing at 150% so "Upcoming" stays one word', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(18),
              child: ViewSwitcher<int>(
                values: const [0, 1, 2],
                labels: const ['Today', 'Upcoming', 'All'],
                selected: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    final p = tester.renderObject<RenderParagraph>(find.text('Upcoming'));
    expect(p.textScaler.scale(10), 15);
    // One line: no mid-word break.
    expect(
      p.getMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(p.size.width + 0.5),
    );
  });
}

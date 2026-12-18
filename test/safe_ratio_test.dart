import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/widgets/safe_ratio.dart';

void main() {
  test('zero over zero is zero, not NaN', () {
    expect(safeRatio(0, 0), 0);
    expect(safeRatio(0, 0).isNaN, isFalse);
  });

  test('a share stays inside the bar', () {
    expect(safeRatio(3, 10), 0.3);
    expect(safeRatio(14, 10), 1);
    expect(safeRatio(-2, 10), 0);
  });

  test('non-finite input is zero', () {
    expect(safeRatio(double.nan, 10), 0);
    expect(safeRatio(2, double.infinity), 0);
    expect(safeShare(double.nan), 0);
    expect(safeShare(1.4), 1);
    expect(safeShare(-0.2), 0);
  });

  testWidgets('a progress bar fed from empty data draws', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LinearProgressIndicator(value: safeRatio(0, 0)),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

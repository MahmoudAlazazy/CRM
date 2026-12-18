import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/features/home/domain/home_overview.dart';
import 'package:sakna_crm/features/home/presentation/widgets/monthly_goal_card.dart';

/// The goal card must survive every number the server can send: a brand-new
/// company at zero, a month that beat its target, and nonsense in between.
void main() {
  Future<void> pumpCard(WidgetTester tester, MonthlyGoal goal, {double width = 390}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: MonthlyGoalCard(goal: goal),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  MonthlyGoal goalWith(double progress, {String percent = '٪0'}) => MonthlyGoal(
        title: 'هدف الشهر',
        subtitle: '0 من 5٬000٬000',
        percentLabel: percent,
        progress: progress,
      );

  testWidgets('zero progress draws without an exception', (WidgetTester tester) async {
    await pumpCard(tester, goalWith(0));
    expect(tester.takeException(), isNull);
    expect(find.text('هدف الشهر'), findsOneWidget);
  });

  testWidgets('over-target progress is clamped', (WidgetTester tester) async {
    await pumpCard(tester, goalWith(1.38, percent: '٪138'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('negative and non-finite progress are clamped', (WidgetTester tester) async {
    await pumpCard(tester, goalWith(-0.4));
    expect(tester.takeException(), isNull);
    await pumpCard(tester, goalWith(double.nan));
    expect(tester.takeException(), isNull);
    await pumpCard(tester, goalWith(double.infinity));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow screen still draws', (WidgetTester tester) async {
    await pumpCard(tester, goalWith(0.5), width: 220);
    expect(tester.takeException(), isNull);
  });
}

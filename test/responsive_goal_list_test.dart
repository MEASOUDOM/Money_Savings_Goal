import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:money_savings_app/models/currency.dart';
import 'package:money_savings_app/models/goal.dart';
import 'package:money_savings_app/widgets/responsive_goal_list.dart';

Goal _goal(int id) {
  return Goal(
    id: id,
    name: 'Goal $id',
    currency: Currency(id: 1, code: 'USD', symbol: '\$', name: 'USD'),
    goalAmount: 1000,
    savedAmount: 200,
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('uses ListView on narrow screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _wrap(
        ResponsiveGoalList(
          goals: List.generate(3, _goal),
          onGoalTap: (_) {},
        ),
      ),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('uses GridView on wide screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _wrap(
        ResponsiveGoalList(
          goals: List.generate(4, _goal),
          onGoalTap: (_) {},
        ),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });
}

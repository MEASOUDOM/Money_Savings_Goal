// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:money_savings_app/models/currency.dart';
import 'package:money_savings_app/models/goal.dart';
import 'package:money_savings_app/widgets/goal_card.dart';

void main() {
  testWidgets('GoalCard renders goal data', (WidgetTester tester) async {
    final goal = Goal(
      id: 1,
      name: 'Trip',
      currency: Currency(id: 1, code: 'USD', symbol: '\$', name: 'USD'),
      goalAmount: 1000,
      savedAmount: 250,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoalCard(goal: goal, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Trip'), findsOneWidget);
    expect(find.text('\$250'), findsOneWidget);
    expect(find.text('\$1000'), findsOneWidget);
  });
}

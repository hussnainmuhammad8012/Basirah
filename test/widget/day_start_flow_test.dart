/// Widget test for the day start flow (plan section 18: "Widget tests for
/// day start flow").
library;

import 'package:basirah/app/basirah_app.dart';
import 'package:basirah/app/router/app_router.dart';
import 'package:basirah/app/router/route_names.dart';
import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/providers/core_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/drift_test_utils.dart';

void main() {
  testWidgets('starting a day: pick type, pick goal, set minutes, add commitment, submit',
      (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    final DateTime now = DateTime.now().toUtc();
    await database.goalsDao.insertGoal(
      GoalsCompanion.insert(id: 'goal-1', title: 'Ship Basirah', createdAt: now, updatedAt: now),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.dayStart)),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: day type (default "single goal" is already selected).
    expect(find.text('What kind of day is today?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: select the goal.
    expect(find.text('Which goal will you work on?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: planned minutes (defaults are fine).
    expect(find.text('How many minutes do you plan to spend?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 4: day-to-day tasks.
    expect(find.text('Day-to-day habitual tasks'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 5: commitments.
    expect(find.text('Your three must-do commitments'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Title').first, 'Write the report');
    await tester.tap(find.text('Start day'));
    await tester.pumpAndSettle();

    // Should land on the day detail screen.
    expect(find.text('Today\u2019s plan'), findsOneWidget);
    expect(find.text('Write the report'), findsOneWidget);

    await flushPendingDriftTimers(tester);
  });
}

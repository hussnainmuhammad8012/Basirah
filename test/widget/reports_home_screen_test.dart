/// Widget tests (plan section 18, Phase 7 deliverable: "User can export
/// daily/weekly/monthly/custom reports."). Export/share buttons are not
/// tapped here since `share_plus`/`printing` need real platform channels;
/// this test only exercises picking a report and rendering its preview.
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
  testWidgets('reports screen defaults to a weekly report and generates a preview', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.reports)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Create a report'), findsOneWidget);
    expect(find.text('Recent exports'), findsOneWidget);
    expect(find.text('No reports exported yet.'), findsOneWidget);

    await tester.tap(find.text('Generate preview'));
    await tester.pumpAndSettle();

    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Weekly Report'), findsOneWidget);

    await flushPendingDriftTimers(tester);
  });

  testWidgets('switching to the goal report shows a goal picker', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    final DateTime now = DateTime.now().toUtc();
    await database.into(database.goals).insert(
          GoalsCompanion.insert(id: 'goal-1', title: 'Finish thesis', createdAt: now, updatedAt: now),
        );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.reports)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Weekly report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goal report').last);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(DropdownButtonFormField<String>, 'Goal'), findsOneWidget);

    await tester.tap(find.widgetWithText(DropdownButtonFormField<String>, 'Goal'));
    await tester.pumpAndSettle();

    expect(find.text('Finish thesis'), findsWidgets);

    await flushPendingDriftTimers(tester);
  });
}

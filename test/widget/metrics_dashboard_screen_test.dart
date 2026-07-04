/// Widget tests (plan section 18, Phase 6 deliverable: "Metrics dashboard
/// works locally.").
library;

import 'package:basirah/app/basirah_app.dart';
import 'package:basirah/app/router/app_router.dart';
import 'package:basirah/app/router/route_names.dart';
import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/providers/core_providers.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/drift_test_utils.dart';

Future<void> _scrollUntilVisible(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(
    finder,
    find.byType(ListView).first,
    const Offset(0, -300),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('metrics dashboard renders every section with no data', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.metrics)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Metrics & Insights'), findsOneWidget);
    expect(find.text('Goals status'), findsOneWidget);
    expect(find.text('No active goals yet.'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Requirement resistance'));
    expect(find.text('Requirement resistance'), findsOneWidget);
    expect(find.text('No requirements yet.'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Craving patterns'));
    expect(find.text('Craving patterns'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Procrastination patterns'));
    expect(find.text('Procrastination patterns'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Cycle repetition analysis'));
    expect(find.text('Cycle repetition analysis'), findsOneWidget);

    await flushPendingDriftTimers(tester);
  });

  testWidgets('metrics dashboard reflects logged goals and craving events', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    final DateTime now = DateTime.now().toUtc();
    await database.into(database.goals).insert(
          GoalsCompanion.insert(id: 'goal-1', title: 'Finish thesis', createdAt: now, updatedAt: now),
        );
    await database.urgeLogsDao.insertCravingCatalog(
      CravingCatalogCompanion.insert(id: 'c1', name: 'Sugar', createdAt: now, updatedAt: now),
    );
    await database.urgeLogsDao.insertCravingEvent(
      CravingEventsCompanion.insert(
        id: 'e1',
        cravingCatalogId: const Value<String?>('c1'),
        occurredAt: now,
        outcome: const Value<String>('survived'),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.metrics)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Finish thesis'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Craving patterns'));
    expect(find.textContaining('Sugar'), findsWidgets);

    await flushPendingDriftTimers(tester);
  });
}

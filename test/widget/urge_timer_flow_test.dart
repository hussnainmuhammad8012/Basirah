/// Widget test for urge timer state transitions (plan section 18, "Widget
/// tests": "Widget test for timer state transitions").
library;

import 'package:basirah/app/basirah_app.dart';
import 'package:basirah/app/router/app_router.dart';
import 'package:basirah/app/router/route_names.dart';
import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/drift_test_utils.dart';

void main() {
  testWidgets('timer starts, prompts for type, completes, and routes to the craving form',
      (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.urgeTimer)),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Running: the countdown ring and a grounding note are visible.
    expect(find.text('90-second timer'), findsOneWidget);
    expect(find.textContaining('remaining'), findsOneWidget);

    // After the first 15-second interval, the low-friction type prompt
    // appears without interrupting the countdown.
    await tester.pump(const Duration(seconds: 15));
    expect(find.text('Is this a craving or procrastination?'), findsOneWidget);

    await tester.tap(find.text('Craving'));
    await tester.pump();
    expect(find.text('Is this a craving or procrastination?'), findsNothing);

    // Finish the remaining countdown.
    await tester.pump(const Duration(seconds: 75));
    expect(find.text('You made it through 90 seconds.'), findsOneWidget);

    await tester.tap(find.text('Survived the urge'));
    await tester.pumpAndSettle();

    // Choosing "craving" routes to the craving quick-log form.
    expect(find.text('Log a craving'), findsOneWidget);

    await flushPendingDriftTimers(tester);
  });

  testWidgets('stopping the timer early still allows recording an outcome',
      (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.urgeTimer)),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.pump(const Duration(seconds: 10));
    await tester.tap(find.text("I'm okay now / stop"));
    await tester.pump();

    expect(find.text('Timer stopped early.'), findsOneWidget);

    await tester.tap(find.text('Grey / partial'));
    await tester.pumpAndSettle();

    // No type was selected, so it routes back rather than to a form.
    expect(find.text('90-second timer'), findsNothing);

    await flushPendingDriftTimers(tester);
  });
}

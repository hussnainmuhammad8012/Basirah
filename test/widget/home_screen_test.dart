/// Widget tests (plan section 18): "App starts." and "Home renders timer
/// button."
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
  testWidgets('app starts and home shows the 90-second timer button', (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[appDatabaseProvider.overrideWithValue(database)],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.home)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start 90-second timer'), findsOneWidget);
    expect(find.text('Basirah'), findsOneWidget);

    await flushPendingDriftTimers(tester);
  });
}

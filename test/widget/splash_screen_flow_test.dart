import 'package:basirah/app/basirah_app.dart';
import 'package:basirah/app/router/app_router.dart';
import 'package:basirah/app/router/route_names.dart';
import 'package:basirah/core/constants/app_settings_keys.dart';
import 'package:basirah/core/database/app_database.dart';
import 'package:basirah/core/database/database_connection.dart';
import 'package:basirah/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/drift_test_utils.dart';
import '../support/fake_secure_storage_service.dart';

void main() {
  testWidgets('splash screen plays animations and routes to onboarding by default',
      (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);
    final FakeSecureStorageService fakeStorage = FakeSecureStorageService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(database),
          secureStorageServiceProvider.overrideWithValue(fakeStorage),
        ],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.splash)),
      ),
    );
    await tester.pump();

    // Verify slogan is rendered on splash
    expect(find.text('SEE. DEBUG. REWIRE.'), findsOneWidget);

    // Wait for the splash duration (2.6 seconds) to trigger transition
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    // Routing redirects to onboarding step
    expect(find.text('Welcome to Basirah'), findsOneWidget);
    await flushPendingDriftTimers(tester);
  });

  testWidgets('splash screen routes to home when onboarding is complete and lock disabled',
      (WidgetTester tester) async {
    final AppDatabase database = AppDatabase(openTestConnection());
    addTearDown(database.close);
    final FakeSecureStorageService fakeStorage = FakeSecureStorageService();

    // Set onboarding completed
    await database.appSettingsDao.setValue(AppSettingsKeys.onboardingCompleted, 'true');

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(database),
          secureStorageServiceProvider.overrideWithValue(fakeStorage),
        ],
        child: BasirahApp(router: buildAppRouter(initialLocation: RouteNames.splash)),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    // Routing redirects to home screen
    expect(find.text('Today'), findsOneWidget);
    await flushPendingDriftTimers(tester);
  });
}

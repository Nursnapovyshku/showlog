import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showlog/core/storage/memory_secure_store.dart';
import 'package:showlog/core/storage/storage_keys.dart';
import 'package:showlog/features/account/providers/account_notifier.dart';
import 'package:showlog/features/account/providers/settings_notifier.dart';
import 'package:showlog/features/account/repositories/fake_auth_repository.dart';
import 'package:showlog/features/catalogue/providers/catalogue_notifier.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:showlog/features/watchlist/providers/watchlist_notifier.dart';
import 'package:showlog/features/watchlist/repositories/fake_watchlist_repository.dart';
import 'package:showlog/main.dart';

/// Builds the whole app with fakes, like `--dart-define=USE_FAKES=true`.
Future<AccountNotifier> pumpApp(
  WidgetTester tester, {
  Map<String, String>? stored,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = const Size(500, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final settings = SettingsNotifier(await SharedPreferences.getInstance());
  final account = AccountNotifier(
    FakeAuthRepository(),
    MemorySecureStore(stored),
  );
  await account.restore();
  final catalogueRepo = FakeCatalogueRepository();
  await tester.pumpWidget(
    ShowLogApp(
      account: account,
      settings: settings,
      catalogueRepository: catalogueRepo,
      catalogue: CatalogueNotifier(catalogueRepo),
      watchlist: WatchlistNotifier(
        FakeWatchlistRepository(),
        catalogueRepo,
        filter: settings.defaultFilter,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return account;
}

void main() {
  testWidgets('no token → Login; valid login → the shows', (tester) async {
    await pumpApp(tester);
    expect(find.text('Log in'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('email')),
      FakeAuthRepository.demoEmail,
    );
    await tester.enterText(
      find.byKey(const Key('password')),
      FakeAuthRepository.demoPassword,
    );
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsNothing);
    expect(find.text('The Office'), findsOneWidget);
  });

  testWidgets('wrong password: the error is shown, still on Login', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(const Key('email')), 'a@b.com');
    await tester.enterText(find.byKey(const Key('password')), 'wrong123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  testWidgets('field validation appears beside the fields', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter your e-mail'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);
  });

  testWidgets('stored token → opens signed in; sign out asks → Login', (
    tester,
  ) async {
    await pumpApp(tester, stored: {StorageKeys.token: 'saved-token'});
    expect(find.text('Log in'), findsNothing);
    expect(find.text('3'), findsOneWidget, reason: 'watchlist badge');

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('dark mode and the default filter survive a restart', (
    tester,
  ) async {
    await pumpApp(
      tester,
      stored: {StorageKeys.token: 't'},
      prefs: {'dark_mode': true, 'default_filter': 'completed'},
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Sherlock'), findsOneWidget);
    expect(find.text('The Office'), findsNothing, reason: 'filtered');
  });
}

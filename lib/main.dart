import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/device_secure_store.dart';
import 'core/storage/file_cache.dart';
import 'features/account/providers/account_notifier.dart';
import 'features/account/providers/settings_notifier.dart';
import 'features/account/repositories/fake_auth_repository.dart';
import 'features/account/screens/about_screen.dart';
import 'features/account/screens/auth_gate.dart';
import 'features/catalogue/models/show.dart';
import 'features/catalogue/providers/catalogue_notifier.dart';
import 'features/catalogue/repositories/catalogue_repository.dart';
import 'features/catalogue/repositories/fake_catalogue_repository.dart';
import 'features/catalogue/repositories/http_catalogue_repository.dart';
import 'features/catalogue/screens/show_detail_screen.dart';
import 'features/watchlist/models/entry_form_args.dart';
import 'features/watchlist/providers/watchlist_notifier.dart';
import 'features/watchlist/repositories/fake_watchlist_repository.dart';
import 'features/watchlist/repositories/http_watchlist_repository.dart';
import 'features/watchlist/repositories/watchlist_repository.dart';
import 'features/watchlist/screens/add_to_watchlist_button.dart';
import 'features/watchlist/screens/entry_form_screen.dart';

/// Composition root (R19): the only file that names Http… classes and
/// decides Fake vs Real from Env.useFakes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance(); // before runApp (R20)
  final store = DeviceSecureStore();
  final navigatorKey = GlobalKey<NavigatorState>();

  final account = AccountNotifier(
    FakeAuthRepository(latency: const Duration(milliseconds: 600)),
    store,
  );
  await account.restore(); // the first frame is already Login or the app

  // 401 from any API → clear the token, close pushed screens, show Login.
  void onUnauthorized() {
    unawaited(account.signOut());
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  final CatalogueRepository catalogueRepo;
  final WatchlistRepository watchlistRepo;
  if (Env.useFakes) {
    const latency = Duration(milliseconds: 400);
    catalogueRepo = FakeCatalogueRepository(latency: latency);
    watchlistRepo = FakeWatchlistRepository(latency: latency);
  } else {
    final client = ApiClient.newHttpClient(); // one client for both APIs
    catalogueRepo = HttpCatalogueRepository(
      ApiClient(
        client,
        host: Env.catalogueHost,
        store: store,
        sendToken: false, // a public API never gets our token
        onUnauthorized: onUnauthorized,
      ),
      FileCache(),
    );
    watchlistRepo = HttpWatchlistRepository(
      ApiClient(
        client,
        host: Env.watchlistHost,
        basePath: Env.watchlistPath,
        store: store,
        onUnauthorized: onUnauthorized,
      ),
    );
    if (Env.watchlistHost.isEmpty) {
      log('WATCHLIST_HOST is empty — see env/prod.example.json', name: 'env');
    }
  }

  final settings = SettingsNotifier(prefs);
  runApp(
    ShowLogApp(
      navigatorKey: navigatorKey,
      account: account,
      settings: settings,
      catalogueRepository: catalogueRepo,
      catalogue: CatalogueNotifier(catalogueRepo),
      watchlist: WatchlistNotifier(
        watchlistRepo,
        catalogueRepo,
        filter: settings.defaultFilter,
      ),
    ),
  );
}

/// Named routes (R28): the screens other than the tabs.
Route<Object?>? onGenerateRoute(RouteSettings settings) {
  final args = settings.arguments;
  final Widget? page = switch (settings.name) {
    Routes.showDetail when args is Show => ShowDetailScreen(
      show: args,
      actions: AddToWatchlistButton(show: args),
    ),
    Routes.entryForm when args is EntryFormArgs => EntryFormScreen(args: args),
    Routes.about => const AboutScreen(),
    _ => null,
  };
  if (page == null) return null;
  return MaterialPageRoute<Object?>(settings: settings, builder: (_) => page);
}

/// The widget tree above every screen: providers, theme, routes.
/// Tests build it with fake repositories.
class ShowLogApp extends StatelessWidget {
  const ShowLogApp({
    super.key,
    required this.account,
    required this.settings,
    required this.catalogueRepository,
    required this.catalogue,
    required this.watchlist,
    this.navigatorKey,
  });

  final AccountNotifier account;
  final SettingsNotifier settings;
  final CatalogueRepository catalogueRepository;
  final CatalogueNotifier catalogue;
  final WatchlistNotifier watchlist;
  final GlobalKey<NavigatorState>? navigatorKey;

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CatalogueRepository>.value(value: catalogueRepository),
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: catalogue),
        ChangeNotifierProvider.value(value: watchlist),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'ShowLog',
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: context.select<SettingsNotifier, ThemeMode>(
            (s) => s.themeMode,
          ),
          home: const AuthGate(),
          onGenerateRoute: onGenerateRoute,
        ),
      ),
    );
  }
}

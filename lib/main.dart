import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/device_secure_store.dart';
import 'core/storage/file_cache.dart';
import 'features/catalogue/models/show.dart';
import 'features/catalogue/providers/catalogue_notifier.dart';
import 'features/catalogue/repositories/catalogue_repository.dart';
import 'features/catalogue/repositories/fake_catalogue_repository.dart';
import 'features/catalogue/repositories/http_catalogue_repository.dart';
import 'features/catalogue/screens/catalogue_screen.dart';
import 'features/catalogue/screens/show_detail_screen.dart';
import 'features/watchlist/models/entry_form_args.dart';
import 'features/watchlist/providers/watchlist_notifier.dart';
import 'features/watchlist/repositories/fake_watchlist_repository.dart';
import 'features/watchlist/repositories/http_watchlist_repository.dart';
import 'features/watchlist/repositories/watchlist_repository.dart';
import 'features/watchlist/screens/add_to_watchlist_button.dart';
import 'features/watchlist/screens/entry_form_screen.dart';
import 'features/watchlist/screens/watchlist_screen.dart';

/// Composition root (R19): the only file that names Http… classes and
/// decides Fake vs Real from Env.useFakes.
void main() {
  const latency = Duration(milliseconds: 400);
  final store = DeviceSecureStore();
  final client = ApiClient.newHttpClient();
  final CatalogueRepository catalogueRepo = Env.useFakes
      ? FakeCatalogueRepository(latency: latency)
      : HttpCatalogueRepository(
          ApiClient(
            client,
            host: Env.catalogueHost,
            store: store,
            sendToken: false,
          ),
          FileCache(),
        );
  final WatchlistRepository watchlistRepo = Env.useFakes
      ? FakeWatchlistRepository(latency: latency)
      : HttpWatchlistRepository(
          ApiClient(
            client,
            host: Env.watchlistHost,
            basePath: Env.watchlistPath,
            store: store,
          ),
        );
  runApp(
    MultiProvider(
      providers: [
        Provider<CatalogueRepository>.value(value: catalogueRepo),
        ChangeNotifierProvider(create: (_) => CatalogueNotifier(catalogueRepo)),
        ChangeNotifierProvider(
          create: (_) => WatchlistNotifier(watchlistRepo, catalogueRepo),
        ),
      ],
      child: MaterialApp(
        title: 'ShowLog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
        home: const _Tabs(),
        onGenerateRoute: onGenerateRoute,
      ),
    ),
  );
}

Route<Object?>? onGenerateRoute(RouteSettings settings) {
  final args = settings.arguments;
  final Widget? page = switch (settings.name) {
    Routes.showDetail when args is Show => ShowDetailScreen(
      show: args,
      actions: AddToWatchlistButton(show: args),
    ),
    Routes.entryForm when args is EntryFormArgs => EntryFormScreen(args: args),
    _ => null,
  };
  if (page == null) return null;
  return MaterialPageRoute<Object?>(settings: settings, builder: (_) => page);
}

/// Temporary two-tab home until the account feature adds the real shell.
class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CatalogueScreen(),
          WatchlistScreen(onBrowse: () => setState(() => _index = 0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Shows'),
          NavigationDestination(icon: Icon(Icons.live_tv), label: 'Watchlist'),
        ],
      ),
    );
  }
}

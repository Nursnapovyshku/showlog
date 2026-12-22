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

/// Composition root (R19): the only file that names Http… classes and
/// decides Fake vs Real from Env.useFakes.
void main() {
  final CatalogueRepository catalogueRepo = Env.useFakes
      ? FakeCatalogueRepository(latency: const Duration(milliseconds: 400))
      : HttpCatalogueRepository(
          ApiClient(
            ApiClient.newHttpClient(),
            host: Env.catalogueHost,
            store: DeviceSecureStore(),
            sendToken: false,
          ),
          FileCache(),
        );
  runApp(
    MultiProvider(
      providers: [
        Provider<CatalogueRepository>.value(value: catalogueRepo),
        ChangeNotifierProvider(create: (_) => CatalogueNotifier(catalogueRepo)),
      ],
      child: MaterialApp(
        title: 'ShowLog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
        home: const CatalogueScreen(),
        onGenerateRoute: (settings) {
          final args = settings.arguments;
          if (settings.name == Routes.showDetail && args is Show) {
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => ShowDetailScreen(show: args),
            );
          }
          return null;
        },
      ),
    ),
  );
}

/// The only place in the app that reads `--dart-define` values (R41).
///
/// Run modes:
///   flutter run --dart-define=USE_FAKES=true            -> no network at all
///   flutter run --dart-define-from-file=env/prod.json   -> real APIs
class Env {
  const Env._();

  /// true -> every repository is a Fake… and the app never touches the network.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  /// Environment name shown on the About screen (dev / demo / prod).
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Public catalogue API (TVmaze).
  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'api.tvmaze.com',
  );

  /// CRUD backend host, e.g. `abc123.mockapi.io` (no scheme, no path).
  static const String watchlistHost = String.fromEnvironment('WATCHLIST_HOST');

  /// Path prefix of the MockAPI project ('' or e.g. `/api/v1`).
  static const String watchlistPath = String.fromEnvironment('WATCHLIST_PATH');

  static String get modeLabel => useFakes ? 'Fake' : 'Real';
}

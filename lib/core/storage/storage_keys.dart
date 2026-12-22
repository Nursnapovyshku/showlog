/// Every storage key in one place so nothing is spelled twice.
class StorageKeys {
  const StorageKeys._();

  // flutter_secure_storage
  static const String token = 'auth_token';
  static const String email = 'auth_email';

  // shared_preferences
  static const String darkMode = 'dark_mode';
  static const String defaultFilter = 'default_filter';
  static const String photoPath = 'photo_path';

  // file cache (application documents directory)
  static const String catalogueCacheFile = 'catalogue_cache.json';
}

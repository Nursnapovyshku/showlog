/// Key-value storage for secrets (the auth token).
/// The real one wraps flutter_secure_storage; tests use [MemorySecureStore].
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

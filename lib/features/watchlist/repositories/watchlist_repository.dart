import '../models/watch_entry.dart';

/// The user's collection with full CRUD (R7, R8). Screens and the notifier
/// see only this interface.
abstract interface class WatchlistRepository {
  Future<List<WatchEntry>> getAll();
  Future<WatchEntry> getById(String id);

  /// Returns the entry as the server saved it, with its new id.
  Future<WatchEntry> create(WatchEntry entry);
  Future<WatchEntry> update(WatchEntry entry);
  Future<void> delete(String id);
}

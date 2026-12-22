import 'dart:developer';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/watch_entry.dart';
import 'watchlist_repository.dart';

/// MockAPI resource `/watchlist` (R8):
/// GET /watchlist · GET /watchlist/:id · POST (201) · PUT (200) ·
/// DELETE (200 or 204). Status expectations are enforced by ApiClient,
/// the Content-Type and the Bearer token are added there too.
class HttpWatchlistRepository implements WatchlistRepository {
  HttpWatchlistRepository(this._api);

  final ApiClient _api;

  static const _path = '/watchlist';
  static const _resource = 'watchlist';

  @override
  Future<List<WatchEntry>> getAll() async {
    final json = await _api.get(_path, resource: _resource);
    if (json is! List) {
      throw const BadResponseException('watchlist: expected a JSON list');
    }
    return List.unmodifiable(json.map(_parse));
  }

  @override
  Future<WatchEntry> getById(String id) async =>
      _parse(await _api.get('$_path/$id', resource: 'watchlist entry $id'));

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    final body = entry.toJson()..remove('id'); // the server assigns the id
    return _parse(await _api.post(_path, body, resource: _resource));
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async => _parse(
    await _api.put(
      '$_path/${entry.id}',
      entry.toJson(),
      resource: 'watchlist entry',
    ),
  );

  @override
  Future<void> delete(String id) =>
      _api.delete('$_path/$id', resource: 'watchlist entry $id');

  /// A wrong type → BadResponseException "watchlist.FIELD: …" + log (R15).
  WatchEntry _parse(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('watchlist: expected a JSON object');
    }
    try {
      return WatchEntry.fromJson(json);
    } on FormatException catch (e) {
      log('watchlist.${e.message}', name: 'api');
      throw BadResponseException('watchlist.${e.message}');
    }
  }
}

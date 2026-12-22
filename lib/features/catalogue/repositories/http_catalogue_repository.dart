import 'dart:developer';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/json_read.dart';
import '../../../core/storage/file_cache.dart';
import '../../../core/storage/storage_keys.dart';
import '../models/catalogue_page.dart';
import '../models/show.dart';
import '../models/show_details.dart';
import 'catalogue_repository.dart';

/// TVmaze over HTTP (https://www.tvmaze.com/api). Public API: no token.
class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api, this._cache);

  final ApiClient _api;
  final FileCache _cache;

  @override
  Future<CataloguePage> browse(int page) async {
    final dynamic body;
    try {
      body = await _api.get(
        '/shows',
        query: {'page': '$page'},
        resource: 'shows',
      );
    } on NotFoundException {
      // TVmaze answers 404 after the last page: the list simply ends.
      return const CataloguePage(shows: []);
    } on NoConnectionException {
      if (page == 0) return _fromCache('');
      rethrow;
    }
    final shows = _parse('shows', () => _showList(body));
    if (page == 0) await _save('', shows);
    return CataloguePage(shows: shows, hasMore: shows.isNotEmpty);
  }

  @override
  Future<CataloguePage> search(String query) async {
    final dynamic body;
    try {
      body = await _api.get(
        '/search/shows',
        query: {'q': query},
        resource: 'search',
      );
    } on NoConnectionException {
      return _fromCache(query);
    }
    final shows = _parse('search', () => _searchList(body));
    await _save(query, shows);
    return CataloguePage(shows: shows); // TVmaze search has no paging
  }

  @override
  Future<ShowDetails> getDetails(int id) async {
    final body = await _api.get(
      '/shows/$id',
      query: {'embed': 'seasons'},
      resource: 'show',
    );
    return _parse('show', () => ShowDetails.fromJson(_object(body)));
  }

  @override
  Future<List<Show>> getByIds(List<int> ids) async {
    // TVmaze has no "many ids" endpoint: one small request per show,
    // in parallel. A show that is gone (404) is left out.
    final shows = await Future.wait(ids.toSet().map(_showOrNull));
    return shows.whereType<Show>().toList(growable: false);
  }

  Future<Show?> _showOrNull(int id) async {
    try {
      final body = await _api.get('/shows/$id', resource: 'show');
      return _parse('show', () => Show.fromJson(_object(body)));
    } on NotFoundException {
      return null;
    }
  }

  // ---- cache (R30) ----

  Future<void> _save(String query, List<Show> shows) => _cache.write(
    StorageKeys.catalogueCacheFile,
    {'query': query, 'shows': shows.map((s) => s.toJson()).toList()},
  );

  /// The last good list for this query, flagged with its age; without one
  /// the NoConnectionException goes on to the honest offline view.
  Future<CataloguePage> _fromCache(String query) async {
    final cached = await _cache.read(StorageKeys.catalogueCacheFile);
    if (cached == null || cached.data['query'] != query) {
      throw const NoConnectionException('Offline and nothing is cached');
    }
    final shows = _parse('cache', () => _showList(cached.data['shows']));
    return CataloguePage(shows: shows, cachedAt: cached.savedAt);
  }

  // ---- parsing (R15) ----

  List<Show> _showList(dynamic body) {
    if (body is! List) throw const FormatException('body: expected a list');
    return List.unmodifiable(body.map((item) => Show.fromJson(_object(item))));
  }

  List<Show> _searchList(dynamic body) {
    if (body is! List) throw const FormatException('body: expected a list');
    return List.unmodifiable(
      body.map((item) {
        final show = JsonRead.optMap(_object(item), 'show');
        if (show == null) throw const FormatException('show: missing');
        return Show.fromJson(show);
      }),
    );
  }

  Map<String, dynamic> _object(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    throw FormatException('item: expected an object, got ${value.runtimeType}');
  }

  /// A wrong type inside fromJson becomes BadResponseException with the
  /// resource and the field in its message, and a log() line (R15, F10).
  T _parse<T>(String resource, T Function() read) {
    try {
      return read();
    } on FormatException catch (e) {
      log('$resource.${e.message}', name: 'api');
      throw BadResponseException('$resource.${e.message}');
    }
  }
}

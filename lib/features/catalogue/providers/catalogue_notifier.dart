import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/catalogue_page.dart';
import '../models/show.dart';
import '../repositories/catalogue_repository.dart';

/// State of the catalogue list (R17): no BuildContext, Navigator or
/// SnackBar here. Two ways the list grows (F4):
/// * empty query → TVmaze pages, the next one loaded at the end of the list;
/// * typed query → search-as-you-type with a debounce.
class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(
    this._repository, {
    this.debounce = const Duration(milliseconds: 500),
  });

  final CatalogueRepository _repository;
  final Duration debounce;

  List<Show> shows = const [];
  bool isLoading = false;
  ApiException? error;

  /// Non-null only when [shows] came from the offline file cache.
  DateTime? cachedAt;

  /// What the user typed ('' = browse all shows page by page).
  String query = '';

  bool hasMore = false;
  bool isLoadingMore = false;
  ApiException? loadMoreError;
  int _page = 0;

  bool get hasLoaded => _requestId > 0;
  bool get isOffline => cachedAt != null;

  String offlineLabel(DateTime now) =>
      'Offline — ${CataloguePage.ageLabel(cachedAt, now)}';

  Timer? _debounceTimer;
  int _requestId = 0;
  bool _disposed = false;

  /// Search-as-you-type: only the last keystroke after [debounce] hits the API.
  void onQueryChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(search(text)));
  }

  /// Loads page 0 (empty query) or the search results, replacing the list.
  Future<void> search(String text) async {
    _debounceTimer?.cancel();
    query = text.trim();
    final requestId = ++_requestId;
    isLoading = true;
    error = null;
    loadMoreError = null;
    isLoadingMore = false; // a page still in flight belongs to the old list
    _notify();
    try {
      final page = query.isEmpty
          ? await _repository.browse(0)
          : await _repository.search(query);
      // A newer search started while this one was in flight: ignore it.
      if (requestId != _requestId) return;
      shows = page.shows;
      cachedAt = page.cachedAt;
      hasMore = page.hasMore && !page.isFromCache;
      _page = 0;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      error = e;
      shows = const [];
      cachedAt = null;
      hasMore = false;
    }
    isLoading = false;
    _notify();
  }

  /// Called when the list is scrolled near its end. One request at a time.
  Future<void> loadMore() async {
    if (!hasMore || isLoading || isLoadingMore || query.isNotEmpty) return;
    final requestId = _requestId;
    isLoadingMore = true;
    loadMoreError = null;
    _notify();
    try {
      final page = await _repository.browse(_page + 1);
      if (requestId != _requestId) return; // a search replaced the list
      _page++;
      // A new list, never `shows.addAll` on the old one.
      shows = List.unmodifiable([...shows, ...page.shows]);
      hasMore = page.hasMore;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;
      loadMoreError = e;
    } finally {
      if (requestId == _requestId) isLoadingMore = false;
    }
    _notify();
  }

  Future<void> retry() => search(query);

  /// The notifier outlives screens, but never notify after dispose (R12).
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}

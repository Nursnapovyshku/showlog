import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../catalogue/models/show.dart';
import '../../catalogue/repositories/catalogue_repository.dart';
import '../models/show_with_entry.dart';
import '../models/watch_entry.dart';
import '../models/watch_status.dart';
import '../repositories/watchlist_repository.dart';

/// State of the watchlist (R17). Joins entries with TVmaze shows (F5) and
/// keeps the list equal to what the server answered (R23).
/// No BuildContext, Navigator or SnackBar here.
class WatchlistNotifier extends ChangeNotifier {
  WatchlistNotifier(this._watchlist, this._catalogue, {WatchStatus? filter})
    : _filter = filter;

  final WatchlistRepository _watchlist;
  final CatalogueRepository _catalogue;

  List<ShowWithEntry> items = const [];
  bool isLoading = false;
  bool hasLoaded = false;
  bool isSaving = false;

  /// The id being deleted, so its menu is disabled while in flight (F7).
  String? deletingId;
  ApiException? error;
  WatchStatus? _filter;
  bool _disposed = false;

  WatchStatus? get filter => _filter;

  /// The filtered view; [items] (the server's data) is never mutated (R16).
  List<ShowWithEntry> get visibleItems => _filter == null
      ? items
      : items.where((i) => i.entry.status == _filter).toList(growable: false);

  /// Shown on the navigation badge with `select` (R18).
  int get count => items.length;

  /// Episodes still to watch across everything being watched.
  int get episodesLeft => items
      .where((i) => i.entry.status == WatchStatus.watching)
      .fold(0, (sum, i) => sum + i.entry.episodesLeft);

  WatchEntry? entryFor(int showId) {
    for (final item in items) {
      if (item.entry.showId == showId) return item.entry;
    }
    return null;
  }

  bool containsShow(int showId) => entryFor(showId) != null;

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      final entries = await _watchlist.getAll();
      final shows = await _showsFor(entries);
      items = ShowWithEntry.join(entries, shows);
    } on ApiException catch (e) {
      // Keep the last known items: an honest offline view + the error (F9).
      error = e;
    }
    isLoading = false;
    hasLoaded = true;
    _notify();
  }

  /// Creates or updates; returns the entry the server saved. Throws
  /// [ApiException] so the form can show it. A second call while one is in
  /// flight is ignored (returns null) — no double submit (R26).
  Future<WatchEntry?> save(WatchEntry entry, {Show? show}) async {
    if (isSaving) return null;
    isSaving = true;
    _notify();
    try {
      final saved = entry.isNew
          ? await _watchlist.create(entry)
          : await _watchlist.update(entry);
      _replace(saved, show);
      return saved;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  /// Removes the row only after the server confirmed the delete (R23).
  Future<void> delete(String id) async {
    if (deletingId != null) return;
    deletingId = id;
    _notify();
    try {
      await _watchlist.delete(id);
      items = items.where((i) => i.entry.id != id).toList(growable: false);
    } finally {
      deletingId = null;
      _notify();
    }
  }

  void setFilter(WatchStatus? value) {
    _filter = value;
    _notify();
  }

  Future<List<Show>> _showsFor(List<WatchEntry> entries) async {
    if (entries.isEmpty) return const [];
    try {
      return await _catalogue.getByIds(entries.map((e) => e.showId).toList());
    } on ApiException {
      return const []; // the join falls back to the saved show names
    }
  }

  void _replace(WatchEntry saved, Show? show) {
    final index = items.indexWhere((i) => i.entry.id == saved.id);
    if (index == -1) {
      items = List.unmodifiable([
        ...items,
        ShowWithEntry(entry: saved, show: show),
      ]);
    } else {
      items = List.unmodifiable([
        for (var i = 0; i < items.length; i++)
          i == index ? items[i].copyWith(entry: saved, show: show) : items[i],
      ]);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

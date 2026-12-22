import '../../../core/api/api_exception.dart';
import '../models/watch_entry.dart';
import '../models/watch_status.dart';
import 'watchlist_repository.dart';

/// In-memory watchlist for USE_FAKES=true and tests (R7, F11).
/// Starts with the same three entries every time; ids are "1", "2", "3"…
/// Set [failWith] to make every call throw.
class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository({
    this.latency = Duration.zero,
    List<WatchEntry>? initial,
  }) : _entries = [...(initial ?? seeds)],
       _nextId = (initial ?? seeds).length + 1;

  final Duration latency;
  final List<WatchEntry> _entries;
  int _nextId;

  ApiException? failWith;

  /// How many create requests reached the "server" (double-submit tests).
  int createCalls = 0;

  static final List<WatchEntry> seeds = List.unmodifiable([
    WatchEntry(
      id: '1',
      showId: 526,
      showName: 'The Office',
      status: WatchStatus.watching,
      episodesWatched: 30,
      totalEpisodes: 53,
      rating: 9,
      startedOn: DateTime(2026, 11, 2),
      note: 'Season 3 next',
    ),
    WatchEntry(
      id: '2',
      showId: 335,
      showName: 'Sherlock',
      status: WatchStatus.completed,
      episodesWatched: 6,
      totalEpisodes: 6,
      rating: 10,
      startedOn: DateTime(2026, 10, 15),
    ),
    WatchEntry(
      id: '3',
      showId: 82,
      showName: 'Game of Thrones',
      status: WatchStatus.planToWatch,
      episodesWatched: 0,
      totalEpisodes: 20,
      startedOn: DateTime(2026, 12, 1),
    ),
  ]);

  @override
  Future<List<WatchEntry>> getAll() async {
    await _delay();
    return List.unmodifiable(_entries);
  }

  @override
  Future<WatchEntry> getById(String id) async {
    await _delay();
    return _find(id);
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    createCalls++;
    await _delay();
    final saved = entry.copyWith(id: '${_nextId++}');
    _entries.add(saved);
    return saved;
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    await _delay();
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index == -1) {
      throw NotFoundException('watchlist entry ${entry.id} was not found');
    }
    _entries[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _delay();
    _find(id);
    _entries.removeWhere((e) => e.id == id);
  }

  WatchEntry _find(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    throw NotFoundException('watchlist entry $id was not found');
  }

  Future<void> _delay() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final error = failWith;
    if (error != null) throw error;
  }
}

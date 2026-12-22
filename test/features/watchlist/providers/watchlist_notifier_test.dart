import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:showlog/features/watchlist/models/watch_entry.dart';
import 'package:showlog/features/watchlist/models/watch_status.dart';
import 'package:showlog/features/watchlist/providers/watchlist_notifier.dart';
import 'package:showlog/features/watchlist/repositories/fake_watchlist_repository.dart';

void main() {
  late FakeWatchlistRepository repo;
  late FakeCatalogueRepository catalogue;
  late WatchlistNotifier notifier;

  setUp(() {
    repo = FakeWatchlistRepository();
    catalogue = FakeCatalogueRepository();
    notifier = WatchlistNotifier(repo, catalogue);
  });

  WatchEntry newEntry() => WatchEntry(
    showId: 431,
    showName: 'Friends',
    status: WatchStatus.planToWatch,
    episodesWatched: 0,
    totalEpisodes: 236,
    startedOn: DateTime(2026, 12, 22),
  );

  test('load: entries joined with their shows', () async {
    await notifier.load();
    expect(notifier.items, hasLength(3));
    expect(notifier.items.first.show?.genres, ['Comedy']);
    expect(notifier.count, 3);
    expect(notifier.containsShow(526), isTrue);
    expect(notifier.error, isNull);
  });

  test('NoConnection: error set, last known items kept', () async {
    await notifier.load();
    repo.failWith = const NoConnectionException();
    await notifier.load();
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, hasLength(3), reason: 'honest offline view');
    expect(notifier.isLoading, isFalse);
  });

  test('catalogue down: rows keep their saved names', () async {
    catalogue.failWith = const NoConnectionException();
    await notifier.load();
    expect(notifier.items.map((i) => i.title), contains('Sherlock'));
    expect(notifier.items.first.show, isNull);
  });

  test('save: a double tap sends one request', () {
    fakeAsync((async) {
      repo = FakeWatchlistRepository(
        latency: const Duration(milliseconds: 100),
      );
      notifier = WatchlistNotifier(repo, catalogue);
      WatchEntry? first;
      WatchEntry? second;
      notifier.save(newEntry()).then((e) => first = e);
      notifier.save(newEntry()).then((e) => second = e);
      async.elapse(const Duration(milliseconds: 200));
      expect(repo.createCalls, 1);
      expect(first?.id, '4');
      expect(second, isNull);
      expect(notifier.items.single.title, 'Friends');
    });
  });

  test('update replaces the row with the server answer', () async {
    await notifier.load();
    final edited = notifier.items.first.entry.copyWith(episodesWatched: 53);
    await notifier.save(edited);
    expect(notifier.items.first.entry.episodesWatched, 53);
    expect(notifier.items.first.show, isNotNull, reason: 'join kept');
  });

  test('delete removes the row only after the server agreed', () async {
    await notifier.load();
    repo.failWith = const ServerException(500, 'x');
    await expectLater(notifier.delete('1'), throwsA(isA<ServerException>()));
    expect(notifier.items, hasLength(3));
    expect(notifier.deletingId, isNull);

    repo.failWith = null;
    await notifier.delete('1');
    expect(notifier.items.map((i) => i.entry.id), ['2', '3']);
  });

  test('filter is a view: the server list is not touched', () async {
    await notifier.load();
    final all = notifier.items;
    notifier.setFilter(WatchStatus.completed);
    expect(notifier.visibleItems.single.title, 'Sherlock');
    expect(notifier.items, same(all));
    notifier.setFilter(null);
    expect(notifier.visibleItems, hasLength(3));
  });

  test('episodesLeft sums only the shows being watched', () async {
    await notifier.load();
    expect(notifier.episodesLeft, 23); // The Office: 53 - 30
  });
}

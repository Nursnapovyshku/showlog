import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/features/catalogue/providers/catalogue_notifier.dart';
import 'package:showlog/features/catalogue/providers/show_detail_notifier.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';

void main() {
  test('empty query → first page of shows, more pages available', () async {
    final notifier = CatalogueNotifier(FakeCatalogueRepository());
    await notifier.search('');
    expect(notifier.shows, hasLength(6));
    expect(notifier.hasMore, isTrue);
    expect(notifier.error, isNull);
    expect(notifier.isLoading, isFalse);
  });

  test('NoConnection → error set, list empty, not loading', () async {
    final repo = FakeCatalogueRepository()
      ..failWith = const NoConnectionException();
    final notifier = CatalogueNotifier(repo);
    await notifier.search('');
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.shows, isEmpty);
    expect(notifier.isLoading, isFalse);
  });

  test('loadMore appends the next page and stops at the end', () async {
    final notifier = CatalogueNotifier(FakeCatalogueRepository());
    await notifier.search('');
    final firstPage = notifier.shows;
    await notifier.loadMore();
    expect(notifier.shows, hasLength(8));
    expect(firstPage, hasLength(6), reason: 'old list is not mutated');
    await notifier.loadMore(); // page 2 is empty → no more pages
    expect(notifier.hasMore, isFalse);
    await notifier.loadMore();
    expect(notifier.shows, hasLength(8));
  });

  test('typing quickly sends one search after the debounce', () {
    fakeAsync((async) {
      final repo = FakeCatalogueRepository();
      final notifier = CatalogueNotifier(repo);
      notifier
        ..onQueryChanged('o')
        ..onQueryChanged('of')
        ..onQueryChanged('office');
      async.elapse(const Duration(milliseconds: 499));
      expect(repo.searchCalls, 0);
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(repo.searchCalls, 1);
      expect(notifier.query, 'office');
      expect(notifier.shows.single.name, 'The Office');
    });
  });

  test('a slow old answer does not replace a newer one', () {
    fakeAsync((async) {
      final repo = FakeCatalogueRepository(
        latency: const Duration(milliseconds: 100),
      );
      final notifier = CatalogueNotifier(repo);
      notifier.search('friends');
      async.elapse(const Duration(milliseconds: 50));
      notifier.search('sherlock');
      async.elapse(const Duration(milliseconds: 200));
      expect(notifier.shows.single.name, 'Sherlock');
    });
  });

  test('detail notifier: seasons loaded; leaving mid-flight is silent', () {
    fakeAsync((async) {
      final repo = FakeCatalogueRepository(
        latency: const Duration(milliseconds: 100),
      );
      final ok = ShowDetailNotifier(repo, 526)..load();
      final left = ShowDetailNotifier(repo, 526)..load();
      left.dispose(); // the user popped the screen
      async.elapse(const Duration(milliseconds: 200));
      expect(ok.details?.totalEpisodes, 53);
      expect(ok.isLoading, isFalse);
      // no "used after being disposed" error was thrown above
    });
  });

  test('detail notifier: unknown show → NotFoundException', () async {
    final notifier = ShowDetailNotifier(FakeCatalogueRepository(), 1);
    await notifier.load();
    expect(notifier.error, isA<NotFoundException>());
  });
}

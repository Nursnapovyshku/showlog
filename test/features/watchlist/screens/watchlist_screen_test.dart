import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:showlog/features/watchlist/providers/watchlist_notifier.dart';
import 'package:showlog/features/watchlist/repositories/fake_watchlist_repository.dart';
import 'package:showlog/features/watchlist/screens/watchlist_screen.dart';

void main() {
  late FakeWatchlistRepository repo;
  var browsed = false;

  Future<void> pump(
    WidgetTester tester, {
    bool empty = false,
    ApiException? failWith,
  }) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeWatchlistRepository(initial: empty ? const [] : null)
      ..failWith = failWith;
    browsed = false;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistNotifier(repo, FakeCatalogueRepository()),
        child: MaterialApp(
          home: WatchlistScreen(onBrowse: () => browsed = true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('data: rows with progress', (tester) async {
    await pump(tester);
    expect(find.text('The Office'), findsOneWidget);
    expect(find.text('30 / 53 episodes (57%)'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
  });

  testWidgets('error: message and a working Retry', (tester) async {
    await pump(tester, failWith: const ServerException(503, 'x'));
    expect(find.textContaining('503'), findsOneWidget);
    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Sherlock'), findsOneWidget);
  });

  testWidgets('empty: a sentence and "Browse shows"', (tester) async {
    await pump(tester, empty: true);
    expect(find.textContaining('watchlist is empty'), findsOneWidget);
    await tester.tap(find.text('Browse shows'));
    expect(browsed, isTrue);
  });

  testWidgets('a filter with no match offers "Show all"', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Dropped'));
    await tester.pump();
    expect(find.text('No shows with the status "Dropped".'), findsOneWidget);
    await tester.tap(find.text('Show all'));
    await tester.pump();
    expect(find.text('The Office'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the row', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Remove "The Office"?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('The Office'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('The Office'), findsNothing);
  });
}

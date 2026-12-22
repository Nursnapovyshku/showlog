import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:showlog/features/catalogue/models/show.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:showlog/features/watchlist/models/entry_form_args.dart';
import 'package:showlog/features/watchlist/models/watch_entry.dart';
import 'package:showlog/features/watchlist/providers/watchlist_notifier.dart';
import 'package:showlog/features/watchlist/repositories/fake_watchlist_repository.dart';
import 'package:showlog/features/watchlist/screens/entry_form_screen.dart';

void main() {
  const friends = Show(id: 431, name: 'Friends');
  late FakeWatchlistRepository repo;
  late List<Object?> results;

  /// A home screen with a button that opens the form and records the result.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeWatchlistRepository(initial: const []);
    results = [];
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistNotifier(repo, FakeCatalogueRepository()),
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await Navigator.push<Object?>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EntryFormScreen(
                      args: EntryFormArgs.create(
                        show: friends,
                        suggestedTotal: 236,
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('prefilled total; an error appears under the right field', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('236'), findsOneWidget);
    await tester.enterText(field('Episodes watched'), '300');
    await tester.pump();
    expect(find.text('Cannot be more than 236'), findsOneWidget);
    expect(repo.createCalls, 0);
  });

  testWidgets('a dirty form asks before leaving; a clean one does not', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('Note (optional)'), 'later');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(results, [null], reason: 'nothing saved');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.pageBack(); // clean → leaves straight away
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
  });

  testWidgets('Save creates on the server and returns the entry', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('Episodes watched'), '10');
    await tester.enterText(field('My rating 1–10 (optional)'), '9');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.createCalls, 1);
    final saved = results.single;
    expect(saved, isA<WatchEntry>());
    expect((saved as WatchEntry).episodesWatched, 10); // checked just above
    expect(saved.rating, 9);
  });
}

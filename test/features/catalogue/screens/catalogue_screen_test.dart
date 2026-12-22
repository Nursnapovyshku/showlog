import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/features/catalogue/providers/catalogue_notifier.dart';
import 'package:showlog/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:showlog/features/catalogue/screens/catalogue_screen.dart';

void main() {
  Future<FakeCatalogueRepository> pump(
    WidgetTester tester, {
    ApiException? failWith,
    Size size = const Size(400, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeCatalogueRepository()..failWith = failWith;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CatalogueNotifier(repo),
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    await tester.pump(); // post-frame first load
    await tester.pump();
    return repo;
  }

  testWidgets('data: the first page of shows', (tester) async {
    await pump(tester);
    expect(find.text('The Office'), findsOneWidget);
    expect(find.text('Sherlock'), findsOneWidget);
  });

  testWidgets('503: the status is in the text and Retry reloads', (
    tester,
  ) async {
    final repo = await pump(tester, failWith: const ServerException(503, 'x'));
    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('The Office'), findsNothing);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('The Office'), findsOneWidget);
    expect(repo.browseCalls, 2);
  });

  testWidgets('empty search: a sentence and "Clear search"', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();
    expect(find.text('No shows found for "zzz".'), findsOneWidget);
    await tester.tap(find.text('Clear search'));
    await tester.pump();
    await tester.pump();
    expect(find.text('The Office'), findsOneWidget);
  });

  testWidgets('from 600 px the list has two columns', (tester) async {
    await pump(tester, size: const Size(900, 800));
    final office = tester.getTopLeft(find.text('The Office'));
    final sherlock = tester.getTopLeft(find.text('Sherlock'));
    expect(office.dy, sherlock.dy, reason: 'same row');
    expect(sherlock.dx, greaterThan(office.dx));
  });
}

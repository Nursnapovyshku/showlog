import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:showlog/core/api/api_client.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/core/storage/file_cache.dart';
import 'package:showlog/core/storage/memory_secure_store.dart';
import 'package:showlog/features/catalogue/repositories/http_catalogue_repository.dart';

import '../models/show_test.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('showlog_repo'));
  tearDown(() => dir.deleteSync(recursive: true));

  HttpCatalogueRepository repo(MockClientHandler handler) =>
      HttpCatalogueRepository(
        ApiClient(
          MockClient(handler),
          host: 'api.tvmaze.com',
          store: MemorySecureStore(),
          sendToken: false,
        ),
        FileCache(directory: () async => dir),
      );

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  test('browse asks the API for the page and parses the shows', () async {
    Uri? asked;
    final page = await repo((req) async {
      asked = req.url;
      return json([officeJson()]);
    }).browse(3);
    expect(asked?.path, '/shows');
    expect(asked?.queryParameters['page'], '3');
    expect(page.shows.single.name, 'The Office');
    expect(page.hasMore, isTrue);
  });

  test('404 after the last page → empty page, no more pages', () async {
    final page = await repo((_) async => http.Response('', 404)).browse(999);
    expect(page.shows, isEmpty);
    expect(page.hasMore, isFalse);
  });

  test('search uses the API query and unwraps {score, show}', () async {
    final page = await repo((req) async {
      expect(req.url.queryParameters['q'], 'office');
      return json([
        {'score': 0.9, 'show': officeJson()},
      ]);
    }).search('office');
    expect(page.shows.single.id, 526);
    expect(page.hasMore, isFalse);
  });

  test('offline → the last good list with its timestamp', () async {
    await repo((_) async => json([officeJson()])).browse(0);
    final page = await repo(
      (_) async => throw const SocketException('offline'),
    ).browse(0);
    expect(page.shows.single.name, 'The Office');
    expect(page.cachedAt, isNotNull);
  });

  test('offline with no cache → NoConnectionException', () async {
    final offline = repo((_) async => throw const SocketException('offline'));
    await expectLater(offline.browse(0), throwsA(isA<NoConnectionException>()));
    await expectLater(
      offline.search('x'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('a wrong type → BadResponseException naming resource and field', () {
    final bad = officeJson()..['name'] = 42;
    expect(
      repo((_) async => json([bad])).browse(0),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('shows'), contains('name')),
        ),
      ),
    );
  });

  test('getByIds leaves out shows that are gone (404)', () async {
    final shows = await repo((req) async {
      if (req.url.path == '/shows/526') return json(officeJson());
      return http.Response('', 404);
    }).getByIds([526, 1]);
    expect(shows.map((s) => s.id), [526]);
  });

  test('getDetails reads the embedded seasons', () async {
    final details = await repo((req) async {
      expect(req.url.queryParameters['embed'], 'seasons');
      return json(
        officeJson()
          ..['_embedded'] = {
            'seasons': [
              {'number': 1, 'episodeOrder': 6},
            ],
          },
      );
    }).getDetails(526);
    expect(details.totalEpisodes, 6);
  });
}

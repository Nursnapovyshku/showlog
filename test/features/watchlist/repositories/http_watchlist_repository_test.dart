import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:showlog/core/api/api_client.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/core/storage/memory_secure_store.dart';
import 'package:showlog/core/storage/storage_keys.dart';
import 'package:showlog/features/watchlist/models/watch_entry.dart';
import 'package:showlog/features/watchlist/repositories/http_watchlist_repository.dart';

import '../models/watch_entry_test.dart';

void main() {
  final requests = <http.Request>[];

  HttpWatchlistRepository repo(int status, Object? body) {
    requests.clear();
    return HttpWatchlistRepository(
      ApiClient(
        MockClient((req) async {
          requests.add(req);
          return http.Response(body == null ? '' : jsonEncode(body), status);
        }),
        host: 'abc.mockapi.io',
        store: MemorySecureStore({StorageKeys.token: 'tok'}),
      ),
    );
  }

  test('getAll: GET /watchlist with the Bearer token', () async {
    final list = await repo(200, [entryJson()]).getAll();
    expect(list.single.showName, 'The Office');
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/watchlist');
    expect(requests.single.headers['Authorization'], 'Bearer tok');
  });

  test('create: POST JSON without an id, expects 201', () async {
    final entry = WatchEntry.fromJson(entryJson()).copyWith(id: '');
    final saved = await repo(201, entryJson()).create(entry);
    final sent = requests.single;
    expect(sent.method, 'POST');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), isNot(contains('id')));
    expect(saved.id, '7');
  });

  test('update: PUT /watchlist/:id; delete: DELETE, 200 accepted', () async {
    final entry = WatchEntry.fromJson(entryJson());
    await repo(200, entryJson()).update(entry);
    expect(requests.single.method, 'PUT');
    expect(requests.single.url.path, '/watchlist/7');

    await repo(200, entryJson()).delete('7');
    expect(requests.single.method, 'DELETE');
  });

  test('404 on getById → NotFoundException', () {
    expect(
      repo(404, 'Not found').getById('99'),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('a wrong field type → BadResponseException naming the field', () {
    expect(
      repo(200, [entryJson()..['totalEpisodes'] = 'many']).getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('watchlist.totalEpisodes'),
        ),
      ),
    );
  });
}

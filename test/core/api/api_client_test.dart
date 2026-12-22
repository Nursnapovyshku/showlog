import 'dart:async';
import 'dart:io';

import 'package:showlog/core/api/api_client.dart';
import 'package:showlog/core/api/api_exception.dart';
import 'package:showlog/core/storage/memory_secure_store.dart';
import 'package:showlog/core/storage/storage_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient _client(
  MockClient mock, {
  Map<String, String>? stored,
  bool sendToken = true,
  void Function()? onUnauthorized,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  mock,
  host: 'example.com',
  store: MemorySecureStore(stored),
  sendToken: sendToken,
  onUnauthorized: onUnauthorized,
  timeout: timeout,
);

void main() {
  test('200 → decoded JSON', () async {
    final api = _client(MockClient((_) async => http.Response('{"a":1}', 200)));
    expect(await api.get('/x'), {'a': 1});
  });

  test('404 → NotFoundException', () async {
    final api = _client(MockClient((_) async => http.Response('', 404)));
    expect(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 → ServerException with the status', () async {
    final api = _client(MockClient((_) async => http.Response('', 500)));
    await expectLater(
      api.get('/x'),
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 500)),
    );
  });

  test('422 → ClientException with the status', () async {
    final api = _client(MockClient((_) async => http.Response('', 422)));
    await expectLater(
      api.get('/x'),
      throwsA(isA<ClientException>().having((e) => e.statusCode, 'code', 422)),
    );
  });

  test('SocketException → NoConnectionException', () async {
    final api = _client(
      MockClient((_) async => throw const SocketException('offline')),
    );
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('a server that never answers → NoConnectionException', () async {
    final api = _client(
      MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 50),
    );
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('401 → UnauthorizedException and onUnauthorized is called', () async {
    var called = false;
    final api = _client(
      MockClient((_) async => http.Response('', 401)),
      onUnauthorized: () => called = true,
    );
    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(called, isTrue);
  });

  test('body that is not JSON → BadResponseException', () async {
    final api = _client(MockClient((_) async => http.Response('<html>', 200)));
    expect(api.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('POST expects 201; delete accepts 200', () async {
    final api = _client(
      MockClient(
        (req) async => http.Response(
          req.method == 'POST' ? '{"id":"1"}' : '',
          req.method == 'POST' ? 201 : 200,
        ),
      ),
    );
    expect(await api.post('/e', {'a': 1}), {'id': '1'});
    expect(await api.delete('/e/1'), isNull);
  });

  test('adds the Bearer token only when sendToken is true', () async {
    final seen = <String?>[];
    MockClient recorder() => MockClient((req) async {
      seen.add(req.headers['Authorization']);
      return http.Response('{}', 200);
    });
    final stored = {StorageKeys.token: 't0k3n'};
    await _client(recorder(), stored: stored).get('/x');
    await _client(recorder(), stored: stored, sendToken: false).get('/x');
    expect(seen, ['Bearer t0k3n', null]);
  });

  test('no host configured → ClientException(0), no request sent', () async {
    var sent = false;
    final api = ApiClient(
      MockClient((_) async {
        sent = true;
        return http.Response('{}', 200);
      }),
      host: '',
      store: MemorySecureStore(),
    );
    await expectLater(
      api.get('/x'),
      throwsA(isA<ClientException>().having((e) => e.statusCode, 'code', 0)),
    );
    expect(sent, isFalse);
  });

  test('query parameters and base path are put into an https URI', () async {
    Uri? seen;
    final api = ApiClient(
      MockClient((req) async {
        seen = req.url;
        return http.Response('[]', 200);
      }),
      host: 'example.com',
      basePath: '/api/v1',
      store: MemorySecureStore(),
    );
    await api.get('/shows', query: {'page': '2'});
    expect(seen.toString(), 'https://example.com/api/v1/shows?page=2');
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import '../storage/storage_keys.dart';
import 'api_exception.dart';

/// The only class that talks HTTP (R5). It owns:
/// * the host and the path prefix (from Env, never hard-coded),
/// * the `Authorization: Bearer` header from secure storage (R9),
/// * the 10-second timeout,
/// * the mapping from status codes / socket errors to [ApiException].
class ApiClient {
  ApiClient(
    this._http, {
    required this.host,
    required SecureStore store,
    this.basePath = '',
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 10),
    this.sendToken = true,
  }) : _store = store;

  /// The one http.Client of the app, created here so that main.dart does
  /// not import package:http (R10).
  static http.Client newHttpClient() => http.Client();

  final http.Client _http;
  final SecureStore _store;
  final String host;
  final String basePath;
  final Duration timeout;

  /// false for a public API that must not receive our token.
  final bool sendToken;

  /// Called on every 401 — main.dart wires it to "sign out and show Login".
  final void Function()? onUnauthorized;

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    String resource = 'resource',
  }) => _send('GET', path, query: query, resource: resource);

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    String resource = 'resource',
  }) => _send('POST', path, body: body, resource: resource, ok: {200, 201});

  Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    String resource = 'resource',
  }) => _send('PUT', path, body: body, resource: resource);

  Future<dynamic> delete(String path, {String resource = 'resource'}) =>
      _send('DELETE', path, resource: resource, ok: {200, 204});

  Future<dynamic> _send(
    String method,
    String path, {
    required String resource,
    Map<String, String>? query,
    Map<String, dynamic>? body,
    Set<int> ok = const {200},
  }) async {
    if (host.isEmpty) {
      // env/prod.json has no host for this API: say so instead of crashing.
      throw ClientException(0, 'No host is configured for $resource');
    }
    final uri = Uri.https(
      host,
      '$basePath$path',
      (query == null || query.isEmpty) ? null : query,
    );
    final request = http.Request(method, uri)..headers.addAll(await _headers());
    if (body != null) request.body = jsonEncode(body);

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException catch (e) {
      throw NoConnectionException('No connection: ${e.message}');
    } on TimeoutException {
      throw const NoConnectionException('The server did not answer in time');
    } on http.ClientException catch (e) {
      throw NoConnectionException('No connection: ${e.message}');
    }
    // R11: method, path, status, time — debug only, never the token.
    if (kDebugMode) {
      log(
        '$method ${uri.path} -> ${response.statusCode} '
        'in ${watch.elapsedMilliseconds} ms',
        name: 'api',
      );
    }
    _check(response, resource, ok);
    return _decode(response, resource);
  }

  Future<Map<String, String>> _headers() async {
    final token = sendToken ? await _store.read(StorageKeys.token) : null;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  void _check(http.Response response, String resource, Set<int> ok) {
    final code = response.statusCode;
    if (ok.contains(code)) return;
    if (code == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException('Your session has expired');
    }
    if (code == 404) throw NotFoundException('$resource was not found');
    if (code >= 400 && code < 500) {
      throw ClientException(code, 'The request for $resource was rejected');
    }
    if (code >= 500) {
      throw ServerException(code, 'The server failed to answer');
    }
    throw BadResponseException('$resource: unexpected status $code');
  }

  dynamic _decode(http.Response response, String resource) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      log('bad JSON for $resource: ${e.message}', name: 'api');
      throw BadResponseException('$resource: the response is not JSON');
    }
  }
}

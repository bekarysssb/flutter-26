import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// Owns the wire (R5). Every request goes through `_send` (timeout, token,
/// logging), `_check` (status → ApiException) and `_decode` (JSON →
/// BadResponseException). Repositories call get / post / put / delete and
/// never touch http themselves.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.store,
    this.apiKey,
    this.timeout = const Duration(seconds: 10),
  });

  /// The app's client: a real http.Client. Tests pass a MockClient to the
  /// main constructor instead.
  ApiClient.standard({required String host, SecureStore? store, String? apiKey})
    : this(http.Client(), host: host, store: store, apiKey: apiKey);

  final http.Client _client;
  final String host;

  /// Where the Bearer token comes from (R9). Null for public APIs.
  final SecureStore? store;

  /// A fixed key for an API that needs one (the catalogue). Sent the same
  /// way as the user's token; an empty key is not sent.
  final String? apiKey;

  /// One place to change it (defence task 3).
  final Duration timeout;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  /// [expect] is the set of 2xx statuses this call accepts: a create
  /// expects 201, so a 200 is a BadResponseException.
  Future<Object?> post(
    String path,
    Object body, {
    Set<int> expect = const {201},
  }) => _request('POST', path, body: body, expect: expect);

  Future<Object?> put(String path, Object body) =>
      _request('PUT', path, body: body, expect: const {200});

  Future<void> delete(String path) =>
      _request('DELETE', path, expect: const {200, 204});

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int>? expect,
  }) async {
    final uri = Uri.https(host, path, query);
    final response = await _send(method, uri, body);
    _check(response, method, path, expect);
    return _decode(response, method, path);
  }

  Future<http.Response> _send(String method, Uri uri, Object? body) async {
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final key = apiKey;
    final token = (key != null && key.isNotEmpty)
        ? key
        : await store?.readToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    final watch = Stopwatch()..start();
    try {
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed)
          .timeout(timeout);
      _log(method, uri, '${response.statusCode}', watch);
      return response;
    } on TimeoutException {
      _log(method, uri, 'timeout', watch);
      throw const NoConnectionException('The server took too long');
    } on SocketException {
      _log(method, uri, 'no connection', watch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(method, uri, 'no connection', watch);
      throw const NoConnectionException();
    }
  }

  void _check(
    http.Response response,
    String method,
    String path,
    Set<int>? expect,
  ) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw NotFoundException('$method $path');
    if (status >= 400 && status < 500) throw RequestException(status);
    if (status >= 500) throw ServerException(status);
    if (status < 200 || status >= 300) {
      throw BadResponseException('$method $path: unexpected status $status');
    }
    if (expect != null && !expect.contains(status)) {
      throw BadResponseException(
        '$method $path: expected ${expect.join(' or ')}, got $status',
      );
    }
  }

  Object? _decode(http.Response response, String method, String path) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw BadResponseException('$method $path: the body is not JSON');
    }
  }

  // R11: method, path, status and time — in debug only, never the token,
  // never the query (it may hold a search the user typed).
  void _log(String method, Uri uri, String status, Stopwatch watch) {
    if (!kDebugMode) return;
    developer.log(
      '$method ${uri.host}${uri.path} → $status in ${watch.elapsedMilliseconds} ms',
      name: 'api',
    );
  }
}

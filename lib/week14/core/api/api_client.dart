import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Owns the wire: builds the Uri, applies the timeout, maps every failure
/// to an [ApiException]. The host comes from outside (Env.host) — this class
/// never reads build-time variables itself.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final String host;
  final Duration timeout;

  Future<Object?> getJson(String path, [Map<String, String>? query]) async {
    final uri = Uri.https(host, path, query);
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const TimeoutApiException();
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusException(response.statusCode);
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const ParseException();
    }
  }
}

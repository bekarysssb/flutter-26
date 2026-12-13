import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trips/core/api/api_client.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/core/storage/memory_secure_store.dart';

ApiClient _client(MockClientHandler handler, {Duration? timeout}) => ApiClient(
  MockClient(handler),
  host: 'example.com',
  timeout: timeout ?? const Duration(seconds: 10),
);

void main() {
  group('status mapping', () {
    test('404 → NotFoundException', () {
      final api = _client((_) async => http.Response('', 404));
      expect(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException with the status', () {
      final api = _client((_) async => http.Response('oops', 500));
      expect(
        api.get('/x'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'code', 500),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      final api = _client((_) async => http.Response('', 401));
      expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('other 4xx → RequestException', () {
      final api = _client((_) async => http.Response('', 422));
      expect(
        api.get('/x'),
        throwsA(
          isA<RequestException>().having((e) => e.statusCode, 'code', 422),
        ),
      );
    });

    test('a create that answers 200 instead of 201 is a bad response', () {
      final api = _client((_) async => http.Response('{}', 200));
      expect(
        api.post('/trips', {'a': 1}),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('transport', () {
    test('SocketException → NoConnectionException', () {
      final api = _client((_) => throw const SocketException('down'));
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test(
      'a server that never answers → NoConnectionException after the timeout',
      () {
        final api = _client(
          (_) => Completer<http.Response>().future,
          timeout: const Duration(milliseconds: 50),
        );
        expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
      },
    );

    test('broken JSON → BadResponseException', () {
      final api = _client((_) async => http.Response('not json', 200));
      expect(api.get('/x'), throwsA(isA<BadResponseException>()));
    });
  });

  test('adds the Bearer token from secure storage, and only there', () async {
    String? auth;
    final api = ApiClient(
      MockClient((request) async {
        auth = request.headers['Authorization'];
        return http.Response('[]', 200);
      }),
      host: 'example.com',
      store: MemorySecureStore('abc'),
    );
    await api.get('/trips');
    expect(auth, 'Bearer abc');
  });

  test('a fixed API key is sent as Bearer; an empty key is not sent', () async {
    final seen = <String?>[];
    http.Response ok(http.Request r) {
      seen.add(r.headers['Authorization']);
      return http.Response('[]', 200);
    }

    await ApiClient(
      MockClient((r) async => ok(r)),
      host: 'api.restcountries.com',
      apiKey: 'rc_test',
    ).get('/countries/v5');
    await ApiClient(
      MockClient((r) async => ok(r)),
      host: 'api.restcountries.com',
      apiKey: '',
    ).get('/countries/v5');
    expect(seen, ['Bearer rc_test', null]);
  });
}

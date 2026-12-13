import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trips/core/api/api_client.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/core/storage/memory_json_cache.dart';
import 'package:trips/features/countries/http_country_repository.dart';

Map<String, dynamic> _japan() => {
  'names': {'common': 'Japan', 'official': 'Japan'},
  'codes': {'alpha_3': 'JPN'},
  'flag': {'url_png': ''},
  'region': 'Asia',
  'capitals': [
    {'name': 'Tokyo'},
  ],
  'population': 125836021,
};

/// The v5 envelope: {"data": {"objects": [...], "meta": {...}}}.
String _envelope(List<Object> objects, {bool more = false}) => jsonEncode({
  'data': {
    'objects': objects,
    'meta': {'count': objects.length, 'more': more},
  },
});

HttpCountryRepository _repo(MockClientHandler handler) => HttpCountryRepository(
  ApiClient(MockClient(handler), host: 'api.restcountries.com', apiKey: 'k'),
  MemoryJsonCache(),
);

void main() {
  test('offline after a good load → the cached list, flagged stale', () async {
    var online = true;
    final repo = _repo((_) async {
      if (!online) throw const SocketException('down');
      return http.Response(_envelope([_japan()]), 200);
    });

    final fresh = await repo.search();
    expect(fresh.savedAt, isNull);

    online = false;
    final cached = await repo.search();
    expect(cached.countries.single.name.common, 'Japan');
    expect(cached.savedAt, isNotNull);
  });

  test(
    'offline with no cache → NoConnectionException (honest offline view)',
    () {
      final repo = _repo((_) => throw const SocketException('down'));
      expect(repo.search(), throwsA(isA<NoConnectionException>()));
    },
  );

  test(
    'pages through the list while meta.more is true; sends the key',
    () async {
      final offsets = <String?>[];
      String? auth;
      final repo = _repo((request) async {
        offsets.add(request.url.queryParameters['offset']);
        auth = request.headers['Authorization'];
        final first = request.url.queryParameters['offset'] == '0';
        return http.Response(_envelope([_japan()], more: first), 200);
      });
      final page = await repo.search();
      expect(offsets, ['0', '1']);
      expect(page.countries, hasLength(2));
      expect(auth, 'Bearer k');
    },
  );

  test('a search with no match (404) is an empty page, not an error', () async {
    final repo = _repo((_) async => http.Response('{"errors":[]}', 404));
    final page = await repo.search(query: 'zzz');
    expect(page.countries, isEmpty);
  });

  test('a wrong field type → BadResponseException naming the field', () {
    final broken = {..._japan(), 'population': 'many'};
    final repo = _repo((_) async => http.Response(_envelope([broken]), 200));
    expect(
      repo.search(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('population'),
        ),
      ),
    );
  });

  test(
    'the old v3.1 deprecation answer (no data.objects) is a bad response',
    () {
      final repo = _repo(
        (_) async => http.Response(
          '{"success":false,"data":null,"errors":[{"message":"deprecated"}]}',
          200,
        ),
      );
      expect(repo.search(), throwsA(isA<BadResponseException>()));
    },
  );
}

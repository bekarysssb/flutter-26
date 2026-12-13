import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trips/core/api/api_client.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/core/storage/memory_json_cache.dart';
import 'package:trips/features/countries/http_country_repository.dart';

const _list = [
  {
    'cca3': 'JPN',
    'name': {'common': 'Japan', 'official': 'Japan'},
    'flags': {'png': ''},
    'region': 'Asia',
    'capital': ['Tokyo'],
    'population': 125836021,
  },
];

void main() {
  test('offline after a good load → the cached list, flagged stale', () async {
    var online = true;
    final repo = HttpCountryRepository(
      ApiClient(
        MockClient((_) async {
          if (!online) throw const SocketException('down');
          return http.Response(jsonEncode(_list), 200);
        }),
        host: 'restcountries.com',
      ),
      MemoryJsonCache(),
    );

    final fresh = await repo.search();
    expect(fresh.savedAt, isNull);

    online = false;
    final cached = await repo.search();
    expect(cached.countries.single.name.common, 'Japan');
    expect(cached.savedAt, isNotNull);
  });

  test('offline with no cache → NoConnectionException (honest offline view)', () {
    final repo = HttpCountryRepository(
      ApiClient(
        MockClient((_) => throw const SocketException('down')),
        host: 'restcountries.com',
      ),
      MemoryJsonCache(),
    );
    expect(repo.search(), throwsA(isA<NoConnectionException>()));
  });

  test('a search with no match (404) is an empty page, not an error', () async {
    final repo = HttpCountryRepository(
      ApiClient(
        MockClient((_) async => http.Response('{"status":404}', 404)),
        host: 'restcountries.com',
      ),
      MemoryJsonCache(),
    );
    final page = await repo.search(query: 'zzz');
    expect(page.countries, isEmpty);
  });

  test('a wrong field type → BadResponseException naming the field', () {
    final broken = [
      {..._list.first, 'population': 'many'},
    ];
    final repo = HttpCountryRepository(
      ApiClient(
        MockClient((_) async => http.Response(jsonEncode(broken), 200)),
        host: 'restcountries.com',
      ),
      MemoryJsonCache(),
    );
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
}

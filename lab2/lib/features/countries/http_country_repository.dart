import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/json/field_error.dart';
import '../../core/storage/json_cache.dart';
import 'country.dart';
import 'country_page.dart';
import 'country_repository.dart';
import 'regions.dart';

/// REST Countries v5 (api.restcountries.com/countries/v5, Bearer API key).
/// Every answer is `{"data": {"objects": [...], "meta": {"more": ...}}}`;
/// the free tier gives at most 100 countries per request, so a full list
/// is fetched page by page.
class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final JsonCache _cache;

  static const _base = '/countries/v5';
  static const _pageSize = 100;
  static const _maxPages = 5; // 250 countries need 3; never loop forever

  // Only what the list shows: smaller answers, faster on mobile data.
  static const _listFields =
      'names.common,names.official,codes.alpha_3,flag.url_png,'
      'flag.description,region,subregion,capitals,population';

  @override
  Future<CountryPage> search({
    String query = '',
    String region = Regions.all,
  }) async {
    final q = query.trim();
    if (q.isNotEmpty) return _search(q, region);

    final key = 'countries_v5_${region.toLowerCase()}';
    try {
      final objects = await _allPages(region: region);
      final countries = _parseList(objects);
      // Only a list that parsed is worth caching.
      await _cache.write(key, objects);
      return CountryPage(countries);
    } on NoConnectionException {
      final cached = await _cache.read(key);
      if (cached == null) rethrow; // no cache → the honest offline view
      return CountryPage(_parseList(cached.json), savedAt: cached.savedAt);
    }
  }

  // The API's own free-text search (R22): `q` spans common, official, native
  // and alternate names; the region filter goes in the same request.
  Future<CountryPage> _search(String q, String region) async {
    try {
      final (objects, _) = await _page(region: region, q: q, offset: 0);
      return CountryPage(_parseList(objects));
    } on NotFoundException {
      return const CountryPage([]); // "nothing matches" is empty, not an error
    }
  }

  Future<List<dynamic>> _allPages({required String region}) async {
    final all = <dynamic>[];
    for (var page = 0; page < _maxPages; page++) {
      final (objects, more) = await _page(region: region, offset: all.length);
      all.addAll(objects);
      if (!more || objects.isEmpty) break;
    }
    return all;
  }

  Future<(List<dynamic>, bool)> _page({
    required String region,
    required int offset,
    String? q,
  }) async {
    final json = await _api.get(
      _base,
      query: {
        'limit': '$_pageSize',
        'offset': '$offset',
        'response_fields': _listFields,
        'region': ?(region == Regions.all ? null : region),
        'q': ?q,
      },
    );
    return _unwrap(json, 'countries');
  }

  @override
  Future<Country> byCode(String code) async {
    final json = await _api.get('$_base/codes.alpha_3/$code');
    final (objects, _) = _unwrap(json, 'country $code');
    if (objects.isEmpty) throw NotFoundException('country $code');
    final item = objects.first;
    if (item is! Map<String, dynamic>) {
      throw BadResponseException('country $code: expected an object');
    }
    try {
      return Country.fromJson(item);
    } on FieldError catch (e) {
      throw BadResponseException('country $code: $e');
    }
  }

  /// `{"data": {"objects": [...], "meta": {"more": true}}}` → (objects, more).
  (List<dynamic>, bool) _unwrap(Object? json, String resource) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final objects = data is Map<String, dynamic> ? data['objects'] : null;
    if (data is! Map<String, dynamic> || objects is! List) {
      throw BadResponseException('$resource: no "data.objects" in the answer');
    }
    final meta = data['meta'];
    final more = meta is Map<String, dynamic> && meta['more'] == true;
    return (objects, more);
  }

  List<Country> _parseList(Object? json) {
    if (json is! List) {
      throw const BadResponseException('countries: expected a list');
    }
    final countries = <Country>[];
    for (final item in json) {
      if (item is! Map<String, dynamic>) {
        throw const BadResponseException('countries: an item is not an object');
      }
      try {
        countries.add(Country.fromJson(item));
      } on FieldError catch (e) {
        throw BadResponseException('country: $e');
      }
    }
    // The API already sorts by names.common; sort again so the cache and the
    // fake behave the same. A new list we own: nothing shared is mutated.
    countries.sort((a, b) => a.name.common.compareTo(b.name.common));
    return countries;
  }
}

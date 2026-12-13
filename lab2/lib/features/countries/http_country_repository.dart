import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/json/field_error.dart';
import '../../core/storage/json_cache.dart';
import 'country.dart';
import 'country_page.dart';
import 'country_repository.dart';
import 'regions.dart';

/// restcountries.com v3.1. The list endpoints must name their fields
/// (at most 10); the detail endpoint returns everything.
class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final JsonCache _cache;

  static const _listFields = 'name,cca3,flags,region,subregion,capital,population';

  @override
  Future<CountryPage> search({
    String query = '',
    String region = Regions.all,
  }) async {
    final q = query.trim().replaceAll('/', '');
    if (q.isNotEmpty) return _searchByName(q, region);

    final key = 'countries_${region.toLowerCase()}';
    final path = region == Regions.all
        ? '/v3.1/all'
        : '/v3.1/region/${region.toLowerCase()}';
    try {
      final json = await _api.get(path, query: {'fields': _listFields});
      final countries = _parseList(json);
      // Only a list that parsed is worth caching.
      await _cache.write(key, json ?? const <Object>[]);
      return CountryPage(countries);
    } on NoConnectionException {
      final cached = await _cache.read(key);
      if (cached == null) rethrow; // no cache → the honest offline view
      return CountryPage(_parseList(cached.json), savedAt: cached.savedAt);
    }
  }

  // The API searches by name; the region is then applied to that short
  // result, so we never download the whole list to filter it (R22).
  Future<CountryPage> _searchByName(String q, String region) async {
    try {
      final json = await _api.get(
        '/v3.1/name/$q',
        query: {'fields': _listFields},
      );
      final found = _parseList(json);
      return CountryPage([
        for (final c in found)
          if (region == Regions.all || c.region == region) c,
      ]);
    } on NotFoundException {
      // restcountries answers 404 when nothing matches: that is "empty".
      return const CountryPage([]);
    }
  }

  @override
  Future<Country> byCode(String code) async {
    final json = await _api.get('/v3.1/alpha/$code');
    // v3.1 answers with a list of one.
    final item = json is List && json.isNotEmpty ? json.first : json;
    if (item is! Map<String, dynamic>) {
      throw BadResponseException('country $code: expected an object');
    }
    try {
      return Country.fromJson(item);
    } on FieldError catch (e) {
      throw BadResponseException('country $code: $e');
    }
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
    // A new list we own, so sorting it mutates nothing shared.
    countries.sort((a, b) => a.name.common.compareTo(b.name.common));
    return countries;
  }
}

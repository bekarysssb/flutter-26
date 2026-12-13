import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_page.dart';
import 'country_repository.dart';
import 'fake_countries_data.dart';
import 'regions.dart';

/// Deterministic catalogue with no network (R7, USE_FAKES). Set [failWith]
/// to see any error state on demand.
class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({
    this.delay = const Duration(milliseconds: 300),
    this.failWith,
  });

  final Duration delay;

  /// When set, every call throws it — e.g. `NoConnectionException()`.
  ApiException? failWith;

  final List<Country> _all = [
    for (final json in fakeCountriesJson) Country.fromJson(json),
  ];

  @override
  Future<CountryPage> search({
    String query = '',
    String region = Regions.all,
  }) async {
    await _wait();
    final q = query.trim().toLowerCase();
    return CountryPage([
      for (final c in _all)
        if ((region == Regions.all || c.region == region) &&
            (q.isEmpty || c.name.common.toLowerCase().contains(q)))
          c,
    ]);
  }

  @override
  Future<Country> byCode(String code) async {
    await _wait();
    for (final c in _all) {
      if (c.code == code) return c;
    }
    throw NotFoundException('country $code');
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}

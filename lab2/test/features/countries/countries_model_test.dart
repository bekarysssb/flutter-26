import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/core/state/view_state.dart';
import 'package:trips/features/countries/countries_model.dart';
import 'package:trips/features/countries/country.dart';
import 'package:trips/features/countries/country_page.dart';
import 'package:trips/features/countries/country_repository.dart';
import 'package:trips/features/countries/fake_country_repository.dart';
import 'package:trips/features/countries/regions.dart';

/// Always answers from "the cache".
class _StaleRepo implements CountryRepository {
  @override
  Future<CountryPage> search({
    String query = '',
    String region = Regions.all,
  }) async => CountryPage(const [], savedAt: DateTime(2026, 12, 1));

  @override
  Future<Country> byCode(String code) => throw UnimplementedError();
}

void main() {
  test('data: loads the fake countries', () async {
    final model = CountriesModel(FakeCountryRepository(delay: Duration.zero));
    await model.load();
    final state = model.state;
    expect(state, isA<Loaded<Country>>());
    expect((state as Loaded<Country>).items, hasLength(6));
  });

  test('NoConnection: becomes Failed with that error', () async {
    final model = CountriesModel(
      FakeCountryRepository(
        delay: Duration.zero,
        failWith: const NoConnectionException(),
      ),
    );
    await model.load();
    final state = model.state;
    expect(state, isA<Failed<Country>>());
    expect((state as Failed<Country>).error, isA<NoConnectionException>());
  });

  test('a cached page is Loaded and stale', () async {
    final model = CountriesModel(_StaleRepo());
    await model.load();
    expect((model.state as Loaded<Country>).isStale, isTrue);
  });

  test('the region filter goes to the repository', () async {
    final model = CountriesModel(FakeCountryRepository(delay: Duration.zero));
    model.selectRegion('Asia'); // starts a load we do not await…
    await model.load(); // …this newer one wins (the generation check)
    final names = (model.state as Loaded<Country>).items.map(
      (c) => c.name.common,
    );
    expect(names, containsAll(['Japan', 'Kazakhstan']));
    expect(names, isNot(contains('France')));
  });
}

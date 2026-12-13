import 'country.dart';
import 'country_page.dart';
import 'regions.dart';

/// The catalogue (R7). Screens and models know only this interface;
/// main.dart decides between the Http and the Fake implementation.
abstract interface class CountryRepository {
  /// Countries whose name matches [query] (through the API's own search),
  /// in [region]. An empty query lists the whole region.
  Future<CountryPage> search({String query = '', String region = Regions.all});

  /// Everything about one country, by its cca3 code.
  Future<Country> byCode(String code);
}

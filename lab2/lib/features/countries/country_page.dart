import 'country.dart';

/// A search result. [savedAt] is set only when the list came from the
/// offline cache — that flag is what shows the stale banner (R30).
class CountryPage {
  const CountryPage(this.countries, {this.savedAt});

  final List<Country> countries;
  final DateTime? savedAt;
}

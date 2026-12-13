import '../../core/json/field_error.dart';
import '../../core/json/json_fields.dart';
import 'country_name.dart';
import 'currency.dart';

/// A country from restcountries.com v3.1 (the catalogue). Immutable (R13);
/// list requests ask only for some fields, so the detail-only fields are
/// nullable or empty (R14).
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flagUrl,
    required this.region,
    required this.population,
    this.flagAlt,
    this.subregion,
    this.capital,
    this.area,
    this.currencies = const [],
    this.languages = const {},
    this.mapsUrl,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final flags = json.optional<Map<String, dynamic>>('flags') ?? const {};
    final capitals = json.optional<List<dynamic>>('capital') ?? const [];
    final currencies =
        json.optional<Map<String, dynamic>>('currencies') ?? const {};
    final languages =
        json.optional<Map<String, dynamic>>('languages') ?? const {};
    final maps = json.optional<Map<String, dynamic>>('maps');

    return Country(
      code: json.field<String>('cca3'),
      name: CountryName.fromJson(json.field<Map<String, dynamic>>('name')),
      flagUrl: flags.optional<String>('png') ?? '',
      flagAlt: flags.optional<String>('alt'),
      region: json.field<String>('region'),
      subregion: json.optional<String>('subregion'),
      capital: capitals.isEmpty ? null : '${capitals.first}',
      // A JSON number may arrive as 19000000 or 1.9e7: read num, convert.
      population: json.field<num>('population').toInt(),
      area: json.optional<num>('area')?.toDouble(),
      currencies: _currencies(currencies),
      languages: {
        for (final entry in languages.entries) entry.key: '${entry.value}',
      },
      mapsUrl: maps?.optional<String>('googleMaps'),
    );
  }

  // "currencies": {"KZT": {"name": ..., "symbol": ...}} — a map of nested
  // objects, each parsed by Currency.fromJson.
  static List<Currency> _currencies(Map<String, dynamic> json) {
    final result = <Currency>[];
    for (final entry in json.entries) {
      final value = entry.value;
      if (value is! Map<String, dynamic>) {
        throw FieldError('currencies.${entry.key}', Map, value);
      }
      result.add(Currency.fromJson(entry.key, value));
    }
    return result;
  }

  /// cca3, e.g. KAZ — the id used by /v3.1/alpha/{code}.
  final String code;
  final CountryName name;
  final String flagUrl;
  final String? flagAlt;
  final String region;
  final String? subregion;
  final String? capital;
  final int population;

  /// km²; only in the detail response.
  final double? area;
  final List<Currency> currencies;

  /// ISO 639 code → language name.
  final Map<String, String> languages;
  final String? mapsUrl;

  /// Derived values live in the model, not in build (R16).
  String get populationLabel {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)} M';
    }
    if (population >= 1000) return '${(population / 1000).toStringAsFixed(0)} K';
    return '$population';
  }

  /// People per km², or null when the area is unknown or zero.
  double? get density {
    final a = area;
    if (a == null || a == 0) return null;
    return population / a;
  }

  Map<String, dynamic> toJson() => {
    'cca3': code,
    'name': name.toJson(),
    'flags': {'png': flagUrl, if (flagAlt != null) 'alt': flagAlt},
    'region': region,
    if (subregion != null) 'subregion': subregion,
    'capital': [if (capital != null) capital],
    'population': population,
    if (area != null) 'area': area,
    'currencies': {for (final c in currencies) c.code: c.toJson()},
    'languages': languages,
    if (mapsUrl != null) 'maps': {'googleMaps': mapsUrl},
  };

  Country copyWith({
    String? code,
    CountryName? name,
    String? flagUrl,
    String? flagAlt,
    String? region,
    String? subregion,
    String? capital,
    int? population,
    double? area,
    List<Currency>? currencies,
    Map<String, String>? languages,
    String? mapsUrl,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    flagUrl: flagUrl ?? this.flagUrl,
    flagAlt: flagAlt ?? this.flagAlt,
    region: region ?? this.region,
    subregion: subregion ?? this.subregion,
    capital: capital ?? this.capital,
    population: population ?? this.population,
    area: area ?? this.area,
    currencies: currencies ?? this.currencies,
    languages: languages ?? this.languages,
    mapsUrl: mapsUrl ?? this.mapsUrl,
  );
}

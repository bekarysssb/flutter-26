import '../../core/json/field_error.dart';
import '../../core/json/json_fields.dart';
import 'country_name.dart';
import 'currency.dart';

/// A country from REST Countries v5 (the catalogue). Immutable (R13). List
/// requests ask only for some fields, so the detail-only ones are nullable
/// or empty (R14).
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
    this.wikipediaUrl,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final codes = json.field<Map<String, dynamic>>('codes');
    final flag = json.optional<Map<String, dynamic>>('flag') ?? const {};
    final area = json.optional<Map<String, dynamic>>('area');
    final links = json.optional<Map<String, dynamic>>('links') ?? const {};

    return Country(
      code: codes.field<String>('alpha_3'),
      name: CountryName.fromJson(json.field<Map<String, dynamic>>('names')),
      flagUrl: flag.optional<String>('url_png') ?? '',
      flagAlt: flag.optional<String>('description'),
      region: json.field<String>('region'),
      subregion: json.optional<String>('subregion'),
      capital: _firstCapital(json.optional<List<dynamic>>('capitals')),
      // A JSON number may arrive as 41798407 or 4.18e7: read num, convert.
      population: json.field<num>('population').toInt(),
      area: area?.optional<num>('kilometers')?.toDouble(),
      currencies: [
        for (final item in _objects(json, 'currencies'))
          Currency.fromJson(item),
      ],
      languages: {
        for (final item in _objects(json, 'languages'))
          item.field<String>('iso639_3'): item.field<String>('name'),
      },
      mapsUrl: links.optional<String>('google_maps'),
      wikipediaUrl: links.optional<String>('wikipedia'),
    );
  }

  /// `"capitals": [{"name": "Astana", "coordinates": {...}}]` → "Astana".
  static String? _firstCapital(List<dynamic>? capitals) {
    if (capitals == null || capitals.isEmpty) return null;
    final first = capitals.first;
    if (first is! Map<String, dynamic>) {
      throw FieldError('capitals', Map, first);
    }
    return first.field<String>('name');
  }

  /// An optional array of nested objects; each item must be an object.
  static List<Map<String, dynamic>> _objects(
    Map<String, dynamic> json,
    String key,
  ) {
    final result = <Map<String, dynamic>>[];
    for (final item in json.optional<List<dynamic>>(key) ?? const []) {
      if (item is! Map<String, dynamic>) throw FieldError(key, Map, item);
      result.add(item);
    }
    return result;
  }

  /// alpha-3, e.g. KAZ — the id of /countries/v5/codes.alpha_3/{code}.
  final String code;
  final CountryName name;
  final String flagUrl;

  /// The API's text description of the flag: the image's semantic label.
  final String? flagAlt;
  final String region;
  final String? subregion;
  final String? capital;
  final int population;

  /// km².
  final double? area;
  final List<Currency> currencies;

  /// ISO 639-3 code → English language name.
  final Map<String, String> languages;
  final String? mapsUrl;
  final String? wikipediaUrl;

  /// Derived values live in the model, not in build (R16).
  String get populationLabel {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)} M';
    }
    if (population >= 1000) {
      return '${(population / 1000).toStringAsFixed(0)} K';
    }
    return '$population';
  }

  /// People per km², or null when the area is unknown or zero.
  double? get density {
    final a = area;
    if (a == null || a == 0) return null;
    return population / a;
  }

  /// The same shape fromJson reads, so the offline cache round-trips.
  Map<String, dynamic> toJson() => {
    'codes': {'alpha_3': code},
    'names': name.toJson(),
    'flag': {'url_png': flagUrl, 'description': ?flagAlt},
    'region': region,
    'subregion': ?subregion,
    'capitals': [
      if (capital != null) {'name': capital},
    ],
    'population': population,
    if (area != null) 'area': {'kilometers': area},
    'currencies': [for (final c in currencies) c.toJson()],
    'languages': [
      for (final e in languages.entries) {'iso639_3': e.key, 'name': e.value},
    ],
    'links': {'google_maps': ?mapsUrl, 'wikipedia': ?wikipediaUrl},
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
    String? wikipediaUrl,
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
    wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
  );
}

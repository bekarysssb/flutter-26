import '../../core/json/json_fields.dart';

/// The nested `name` object of a country (R13): parsed by its own fromJson.
class CountryName {
  const CountryName({required this.common, required this.official});

  factory CountryName.fromJson(Map<String, dynamic> json) => CountryName(
    common: json.field<String>('common'),
    official: json.field<String>('official'),
  );

  final String common;
  final String official;

  Map<String, dynamic> toJson() => {'common': common, 'official': official};

  CountryName copyWith({String? common, String? official}) => CountryName(
    common: common ?? this.common,
    official: official ?? this.official,
  );
}

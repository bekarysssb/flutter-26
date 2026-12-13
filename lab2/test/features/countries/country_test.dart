import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/json/field_error.dart';
import 'package:trips/features/countries/country.dart';

Map<String, dynamic> kazakhstan() => {
  'cca3': 'KAZ',
  'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'flags': {'png': 'https://flagcdn.com/w320/kz.png'},
  'region': 'Asia',
  'capital': ['Astana'],
  'population': 18754440,
  'area': 2724900,
  'currencies': {
    'KZT': {'name': 'Kazakhstani tenge', 'symbol': '₸'},
  },
  'languages': {'kaz': 'Kazakh'},
};

void main() {
  test('fromJson reads the nested name, currencies and an int area', () {
    final c = Country.fromJson(kazakhstan());
    expect(c.name.common, 'Kazakhstan');
    expect(c.capital, 'Astana');
    expect(c.area, 2724900.0); // an int in JSON, a double in Dart
    expect(c.currencies.single.code, 'KZT');
    expect(c.subregion, isNull); // absent → null, not a crash
  });

  test('a wrong type is a FieldError that names the field', () {
    final json = kazakhstan()..['population'] = '18 million';
    expect(
      () => Country.fromJson(json),
      throwsA(isA<FieldError>().having((e) => e.field, 'field', 'population')),
    );
  });

  test('toJson round-trips through fromJson', () {
    final c = Country.fromJson(kazakhstan());
    final back = Country.fromJson(c.toJson());
    expect(back.code, c.code);
    expect(back.name.official, c.name.official);
    expect(back.currencies.single.symbol, '₸');
    expect(back.languages, c.languages);
  });

  test('density is derived in the model', () {
    final c = Country.fromJson(kazakhstan());
    expect(c.density, closeTo(6.88, 0.01));
    expect(c.copyWith(area: 0).density, isNull);
  });
}

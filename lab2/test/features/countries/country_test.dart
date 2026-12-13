import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/json/field_error.dart';
import 'package:trips/features/countries/country.dart';

/// One item of `data.objects` from REST Countries v5.
Map<String, dynamic> kazakhstan() => {
  'names': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'codes': {'alpha_2': 'KZ', 'alpha_3': 'KAZ'},
  'flag': {'url_png': 'https://flags.restcountries.com/v5/w640/kz.png'},
  'region': 'Asia',
  'capitals': [
    {
      'name': 'Astana',
      'coordinates': {'lat': 51.16, 'lng': 71.45},
    },
  ],
  'population': 18754440,
  'area': {'kilometers': 2724900, 'miles': 1052089.6},
  'currencies': [
    {'code': 'KZT', 'name': 'Kazakhstani tenge', 'symbol': '₸'},
  ],
  'languages': [
    {'iso639_3': 'kaz', 'name': 'Kazakh', 'native_name': 'Қазақ тілі'},
  ],
  'links': {'google_maps': 'https://goo.gl/maps/x'},
};

void main() {
  test(
    'fromJson reads the nested names, capitals, currencies and an int area',
    () {
      final c = Country.fromJson(kazakhstan());
      expect(c.code, 'KAZ');
      expect(c.name.common, 'Kazakhstan');
      expect(c.capital, 'Astana');
      expect(c.area, 2724900.0); // an int in JSON, a double in Dart
      expect(c.currencies.single.code, 'KZT');
      expect(c.languages, {'kaz': 'Kazakh'});
      expect(c.subregion, isNull); // absent → null, not a crash
    },
  );

  test('a wrong type is a FieldError that names the field', () {
    final json = kazakhstan()..['population'] = '18 million';
    expect(
      () => Country.fromJson(json),
      throwsA(isA<FieldError>().having((e) => e.field, 'field', 'population')),
    );
  });

  test(
    'toJson round-trips through fromJson (that is what the cache stores)',
    () {
      final c = Country.fromJson(kazakhstan());
      final back = Country.fromJson(c.toJson());
      expect(back.code, c.code);
      expect(back.name.official, c.name.official);
      expect(back.capital, 'Astana');
      expect(back.currencies.single.symbol, '₸');
      expect(back.languages, c.languages);
      expect(back.mapsUrl, c.mapsUrl);
    },
  );

  test('density is derived in the model', () {
    final c = Country.fromJson(kazakhstan());
    expect(c.density, closeTo(6.88, 0.01));
    expect(c.copyWith(area: 0).density, isNull);
  });
}

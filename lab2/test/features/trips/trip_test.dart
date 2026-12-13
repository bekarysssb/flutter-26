import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/json/field_error.dart';
import 'package:trips/features/trips/trip.dart';
import 'package:trips/features/trips/trip_status.dart';

Map<String, dynamic> tripJson() => {
  'id': '7',
  'countryCode': 'JPN',
  'countryName': 'Japan',
  'startDate': '2027-04-01T00:00:00.000',
  'endDate': '2027-04-10T00:00:00.000',
  'budget': 900000, // an int in JSON
  'status': 'planned',
};

void main() {
  test(
    'fromJson: dates parsed, int budget read as num, nullable fields null',
    () {
      final trip = Trip.fromJson(tripJson());
      expect(trip.startDate, DateTime(2027, 4, 1));
      expect(trip.budget, 900000.0);
      expect(trip.status, TripStatus.planned);
      expect(trip.notes, isNull);
      expect(trip.rating, isNull);
    },
  );

  test('a wrong type is a FieldError for that field', () {
    final json = tripJson()..['budget'] = 'a lot';
    expect(
      () => Trip.fromJson(json),
      throwsA(isA<FieldError>().having((e) => e.field, 'field', 'budget')),
    );
  });

  test('an unknown status is a FieldError, not a crash', () {
    final json = tripJson()..['status'] = 'cancelled';
    expect(() => Trip.fromJson(json), throwsA(isA<FieldError>()));
  });

  test('toJson round-trips; the create body has no id', () {
    final trip = Trip.fromJson({...tripJson(), 'notes': 'Sakura', 'rating': 4});
    final back = Trip.fromJson(trip.toJson());
    expect(back.notes, 'Sakura');
    expect(back.rating, 4);
    expect(back.endDate, trip.endDate);
    expect(trip.toCreateJson().containsKey('id'), isFalse);
  });

  test('a rating outside 1–5 from the server becomes "no rating"', () {
    expect(Trip.fromJson({...tripJson(), 'rating': 39}).rating, isNull);
    expect(Trip.fromJson({...tripJson(), 'rating': 0}).rating, isNull);
    expect(Trip.fromJson({...tripJson(), 'rating': 5}).rating, 5);
  });

  test('one night is "1 night", not "1 nights" (the 1.0.1 fix)', () {
    final oneNight = Trip.fromJson({
      ...tripJson(),
      'endDate': '2027-04-02T00:00:00.000',
    });
    expect(oneNight.nightsLabel, '1 night');
    expect(Trip.fromJson(tripJson()).nightsLabel, '9 nights');
  });

  test('nights and daysUntil are derived in the model', () {
    final trip = Trip.fromJson(tripJson());
    expect(trip.nights, 9);
    expect(trip.daysUntil(DateTime(2027, 3, 30, 18)), 2);
  });
}

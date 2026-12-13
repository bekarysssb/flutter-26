import 'package:flutter_test/flutter_test.dart';
import 'package:trips/features/trips/trip_validators.dart';

void main() {
  test('the end date must come after the start date', () {
    final start = DateTime(2027, 1, 10);
    expect(TripValidators.endDate(start, DateTime(2027, 1, 9)), isNotNull);
    expect(TripValidators.endDate(start, start), isNotNull);
    expect(TripValidators.endDate(start, DateTime(2027, 1, 11)), isNull);
  });

  test('the end date rule works in either order of input', () {
    // End picked first, start still empty: only "pick a date" matters.
    expect(TripValidators.endDate(null, DateTime(2027, 1, 1)), isNull);
    expect(TripValidators.endDate(DateTime(2027, 1, 1), null), 'Pick a date');
  });

  test('budget: required, a number, above zero', () {
    expect(TripValidators.budget(''), isNotNull);
    expect(TripValidators.budget('abc'), isNotNull);
    expect(TripValidators.budget('0'), isNotNull);
    expect(TripValidators.budget('150 000'), isNull);
  });
}

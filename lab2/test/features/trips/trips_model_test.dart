import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/api/api_exception.dart';
import 'package:trips/core/state/view_state.dart';
import 'package:trips/features/trips/fake_trip_repository.dart';
import 'package:trips/features/trips/trip.dart';
import 'package:trips/features/trips/trip_status.dart';
import 'package:trips/features/trips/trips_model.dart';

Trip _newTrip() => Trip(
  id: '',
  countryCode: 'KAZ',
  countryName: 'Kazakhstan',
  startDate: DateTime(2027, 1, 1),
  endDate: DateTime(2027, 1, 5),
  budget: 100000,
  status: TripStatus.planned,
);

void main() {
  late FakeTripRepository repo;
  late TripsModel model;

  setUp(() {
    repo = FakeTripRepository(delay: Duration.zero);
    model = TripsModel(repo);
  });

  test('data: the seeded trips', () async {
    await model.load();
    expect(model.count, 2);
  });

  test('NoConnection: Failed with that error', () async {
    repo.failWith = const NoConnectionException();
    await model.load();
    expect((model.state as Failed<Trip>).error, isA<NoConnectionException>());
  });

  test('create shows the server answer, with the id it assigned', () async {
    await model.load();
    final saved = await model.create(_newTrip());
    expect(saved.id, isNotEmpty);
    expect(model.count, 3);
  });

  test('a failed delete keeps the trip: the list follows the server', () async {
    await model.load();
    repo.failWith = ServerException(500);
    await expectLater(model.delete('1'), throwsA(isA<ServerException>()));
    expect(model.count, 2);

    repo.failWith = null;
    await model.delete('1');
    expect(model.count, 1);
  });

  test('byStartDate sorts a copy; the server order is untouched', () async {
    await model.load();
    final sorted = model.byStartDate;
    expect(sorted.first.countryName, 'France'); // June 2026 before April 2027
    final serverOrder = (model.state as Loaded<Trip>).items;
    expect(serverOrder.first.countryName, 'Japan');
  });
}

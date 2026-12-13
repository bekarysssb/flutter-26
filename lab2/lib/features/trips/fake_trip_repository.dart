import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

/// In-memory CRUD with fixed seed data (R7): deterministic, works offline,
/// fails on demand through [failWith].
class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.delay = const Duration(milliseconds: 300),
    this.failWith,
    List<Trip>? seed,
  }) {
    for (final trip in seed ?? _defaultSeed) {
      _trips[trip.id] = trip;
      _nextId = (int.tryParse(trip.id) ?? _nextId) + 1;
    }
  }

  final Duration delay;

  /// When set, every call throws it.
  ApiException? failWith;

  final _trips = <String, Trip>{};
  int _nextId = 1;

  static final _defaultSeed = [
    Trip(
      id: '1',
      countryCode: 'JPN',
      countryName: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 900000,
      status: TripStatus.planned,
      notes: 'Cherry blossom season',
    ),
    Trip(
      id: '2',
      countryCode: 'FRA',
      countryName: 'France',
      startDate: DateTime(2026, 6, 12),
      endDate: DateTime(2026, 6, 19),
      budget: 650000,
      status: TripStatus.done,
      rating: 5,
    ),
  ];

  @override
  Future<List<Trip>> getAll() async {
    await _wait();
    return _trips.values.toList();
  }

  @override
  Future<Trip> getById(String id) async {
    await _wait();
    return _trips[id] ?? (throw NotFoundException('trip $id'));
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _wait();
    final saved = trip.copyWith(id: '${_nextId++}');
    _trips[saved.id] = saved;
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _wait();
    if (!_trips.containsKey(trip.id)) {
      throw NotFoundException('trip ${trip.id}');
    }
    _trips[trip.id] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    if (_trips.remove(id) == null) throw NotFoundException('trip $id');
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }
}

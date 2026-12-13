import 'trip.dart';

/// The collection: full CRUD against the backend named in TEAM.md (R8).
abstract interface class TripRepository {
  Future<List<Trip>> getAll();

  Future<Trip> getById(String id);

  /// Returns the trip as the server saved it, with its new id.
  Future<Trip> create(Trip trip);

  Future<Trip> update(Trip trip);

  Future<void> delete(String id);
}

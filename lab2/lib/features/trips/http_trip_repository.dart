import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/json/field_error.dart';
import 'trip.dart';
import 'trip_repository.dart';

/// Trips on MockAPI (or any json-server-like backend): GET / POST / PUT /
/// DELETE on {base}/trips. Status expectations are enforced by ApiClient:
/// 201 on create, 200 on update, 200 or 204 on delete.
class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api, {required String base}) : _path = '$base/trips';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_path);
    if (json is! List) {
      throw const BadResponseException('trips: expected a list');
    }
    return [for (final item in json) _parse(item)];
  }

  @override
  Future<Trip> getById(String id) async => _parse(await _api.get('$_path/$id'));

  @override
  Future<Trip> create(Trip trip) async =>
      _parse(await _api.post(_path, trip.toCreateJson()));

  @override
  Future<Trip> update(Trip trip) async =>
      _parse(await _api.put('$_path/${trip.id}', trip.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  Trip _parse(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('trip: expected an object');
    }
    try {
      return Trip.fromJson(json);
    } on FieldError catch (e) {
      throw BadResponseException('trip ${json['id']}: $e');
    }
  }
}

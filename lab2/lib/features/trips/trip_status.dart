import '../../core/json/field_error.dart';

/// Where a trip stands. Stored on the server by [name].
enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  done('Done');

  const TripStatus(this.label);

  final String label;

  /// An unknown value from the server is a FieldError, not a crash.
  static TripStatus fromName(String value) {
    for (final status in values) {
      if (status.name == value) return status;
    }
    throw FieldError('status', TripStatus, value);
  }
}

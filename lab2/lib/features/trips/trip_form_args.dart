import 'trip.dart';

/// What the form needs: an existing trip to edit, or a country to plan a
/// new trip to.
class TripFormArgs {
  const TripFormArgs.edit(Trip this.trip)
    : countryCode = null,
      countryName = null;

  const TripFormArgs.create({
    required String this.countryCode,
    required String this.countryName,
  }) : trip = null;

  final Trip? trip;
  final String? countryCode;
  final String? countryName;
}

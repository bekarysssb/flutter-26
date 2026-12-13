import '../features/auth/auth_repository.dart';
import '../features/auth/fake_auth_repository.dart';
import '../features/countries/country_repository.dart';
import '../features/countries/fake_country_repository.dart';
import '../features/settings/photo_service.dart';
import '../features/settings/settings_model.dart';
import '../features/trips/fake_trip_repository.dart';
import '../features/trips/memories_model.dart';
import '../features/trips/trip_repository.dart';
import 'storage/secure_store.dart';

/// Everything the app needs, decided once in main.dart (R19). Only main.dart
/// names the Http… classes; this file knows only interfaces and fakes.
class AppDeps {
  const AppDeps({
    required this.countries,
    required this.trips,
    required this.auth,
    required this.store,
    required this.settings,
    required this.memories,
    required this.photos,
  });

  /// The whole app with no network: USE_FAKES=true, tests, the defence
  /// machine.
  factory AppDeps.fakes({
    required SecureStore store,
    required SettingsModel settings,
    required MemoriesModel memories,
    Duration delay = const Duration(milliseconds: 300),
  }) => AppDeps(
    countries: FakeCountryRepository(delay: delay),
    trips: FakeTripRepository(delay: delay),
    auth: FakeAuthRepository(delay: delay),
    store: store,
    settings: settings,
    memories: memories,
    photos: PhotoService(),
  );

  final CountryRepository countries;
  final TripRepository trips;
  final AuthRepository auth;
  final SecureStore store;
  final SettingsModel settings;
  final MemoriesModel memories;
  final PhotoService photos;
}

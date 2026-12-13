// The only file in lib/ that reads build-time variables (R41).
// Values are compile-time constants baked in by --dart-define or
// --dart-define-from-file=env/<name>.json; they never change at runtime.

abstract final class Env {
  /// local · staging · prod — shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// true → every repository is a Fake…; the app needs no network at all.
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// Read-only catalogue API: REST Countries v5.
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'api.restcountries.com',
  );

  /// REST Countries API key. Lives only in env/keys.local.json, which is
  /// gitignored (R40): never in a committed file.
  static const catalogueKey = String.fromEnvironment('CATALOGUE_KEY');

  /// CRUD backend for trips, e.g. 6650a1b2c3d4e5f6a7b8c9d0.mockapi.io
  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: 'example.mockapi.io',
  );

  /// Path prefix of the CRUD backend, e.g. /api/v1 on MockAPI.
  static const collectionBase = String.fromEnvironment(
    'COLLECTION_BASE',
    defaultValue: '/api/v1',
  );

  /// Login endpoint host (dummyjson.com has a real /auth/login with a JWT).
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}

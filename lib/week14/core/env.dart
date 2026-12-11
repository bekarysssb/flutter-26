// lib/week14/core/env.dart — the only file that knows the variable names.
// Everything here is a compile-time constant: the values are baked into the
// binary by --dart-define / --dart-define-from-file and cannot change at runtime.

abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}

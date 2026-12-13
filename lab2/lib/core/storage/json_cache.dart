import 'cached_json.dart';

/// The last good response for a key, with the time it was saved (R30).
/// Two implementations: a file in the documents directory for the app,
/// memory for tests and fakes.
abstract interface class JsonCache {
  Future<void> write(String key, Object json);

  /// Null when nothing was saved for [key] or the file is unreadable.
  Future<CachedJson?> read(String key);
}

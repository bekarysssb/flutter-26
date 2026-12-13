import 'cached_json.dart';
import 'json_cache.dart';

/// Cache in memory: for tests and for the fake build.
class MemoryJsonCache implements JsonCache {
  MemoryJsonCache({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _entries = <String, CachedJson>{};

  @override
  Future<void> write(String key, Object json) async {
    _entries[key] = CachedJson(json, _clock());
  }

  @override
  Future<CachedJson?> read(String key) async => _entries[key];
}

import 'dart:convert';
import 'dart:io';

import 'cached_json.dart';
import 'json_cache.dart';

/// One JSON file per key in the documents directory (R30, R32): the OS never
/// clears it, unlike getTemporaryDirectory(). The timestamp is written with
/// the data, so the stale banner can say how old the list is.
class FileJsonCache implements JsonCache {
  FileJsonCache(this._dir);

  /// getApplicationDocumentsDirectory(), resolved once in main.dart.
  final Directory _dir;

  File _file(String key) => File('${_dir.path}/cache_$key.json');

  @override
  Future<void> write(String key, Object json) async {
    final payload = {
      'savedAt': DateTime.now().toIso8601String(),
      'data': json,
    };
    await _file(key).writeAsString(jsonEncode(payload), flush: true);
  }

  @override
  Future<CachedJson?> read(String key) async {
    final file = _file(key);
    if (!await file.exists()) return null;
    try {
      final payload = jsonDecode(await file.readAsString());
      if (payload is! Map<String, dynamic>) return null;
      final savedAt = DateTime.tryParse(payload['savedAt'] as String? ?? '');
      if (savedAt == null) return null;
      return CachedJson(payload['data'], savedAt);
    } on FormatException {
      // A half-written file is no cache at all: show the honest offline view.
      return null;
    }
  }
}

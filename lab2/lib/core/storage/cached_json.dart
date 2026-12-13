/// A cached body and when it was written.
class CachedJson {
  const CachedJson(this.json, this.savedAt);

  final Object? json;
  final DateTime savedAt;
}

import 'field_error.dart';

/// Typed reads for fromJson without `!` and without bare `as` (R14):
/// a wrong type becomes a FieldError that names the field.
extension JsonFields on Map<String, dynamic> {
  /// A required field of type [T]. Use `num` for numbers and convert.
  T field<T extends Object>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FieldError(key, T, value);
  }

  /// A nullable field: null when absent, FieldError when the type is wrong.
  T? optional<T extends Object>(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FieldError(key, T, value);
  }

  /// An ISO-8601 date string → DateTime.
  DateTime date(String key) {
    final raw = field<String>(key);
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) throw FieldError(key, DateTime, raw);
    return parsed;
  }
}

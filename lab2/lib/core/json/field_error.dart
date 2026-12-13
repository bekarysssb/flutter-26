/// Thrown by a model's fromJson when a field is missing or has the wrong
/// type. The repository turns it into a BadResponseException that names the
/// resource and the field (R15).
class FieldError implements Exception {
  const FieldError(this.field, this.expected, this.actual);

  final String field;
  final Type expected;
  final Object? actual;

  @override
  String toString() => actual == null
      ? 'field "$field" is missing (expected $expected)'
      : 'field "$field" is ${actual.runtimeType}, expected $expected';
}

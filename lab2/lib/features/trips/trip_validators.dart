/// Form rules as plain functions, so they are unit-tested without widgets.
/// Each returns null when the value is valid, or the message to show
/// beside the field.
abstract final class TripValidators {
  static String? date(DateTime? value) =>
      value == null ? 'Pick a date' : null;

  /// Depends on another field: the end must come after the start.
  static String? endDate(DateTime? start, DateTime? end) {
    if (end == null) return 'Pick a date';
    if (start != null && !end.isAfter(start)) {
      return 'The trip must end after it starts';
    }
    return null;
  }

  static String? budget(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a budget';
    final amount = double.tryParse(text.replaceAll(' ', ''));
    if (amount == null) return 'Numbers only';
    if (amount <= 0) return 'The budget must be above zero';
    return null;
  }

  static String? notes(String? value) =>
      (value?.length ?? 0) > 500 ? 'Keep notes under 500 characters' : null;
}

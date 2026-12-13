import '../../core/json/json_fields.dart';
import 'trip_status.dart';

/// A trip the user plans — the collection, stored on the CRUD backend.
/// Immutable (R13); fromJson / toJson round-trip.
class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.status,
    this.notes,
    this.rating,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    // MockAPI sends "1", json-server may send 1: accept both as text.
    id: '${json.field<Object>('id')}',
    countryCode: json.field<String>('countryCode'),
    countryName: json.field<String>('countryName'),
    startDate: json.date('startDate'),
    endDate: json.date('endDate'),
    budget: json.field<num>('budget').toDouble(),
    status: TripStatus.fromName(json.field<String>('status')),
    notes: json.optional<String>('notes'),
    rating: _validRating(json.optional<num>('rating')),
  );

  /// Ratings are 1–5. Anything else from the server (MockAPI fills Number
  /// fields with random values like 39) is "no rating", so the form's
  /// dropdown never receives a value it has no item for.
  static int? _validRating(num? value) {
    final rating = value?.toInt();
    if (rating == null || rating < 1 || rating > 5) return null;
    return rating;
  }

  /// Empty for a trip that the server has not created yet.
  final String id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;

  /// In tenge.
  final double budget;
  final TripStatus status;
  final String? notes;

  /// 1–5, usually set after the trip is done.
  final int? rating;

  bool get isNew => id.isEmpty;

  /// Derived values live in the model (R16).
  int get nights => endDate.difference(startDate).inDays;

  /// "1 night", "9 nights" — fixed in 1.0.1 (it said "1 nights").
  String get nightsLabel => nights == 1 ? '1 night' : '$nights nights';

  double get budgetPerNight => nights <= 0 ? budget : budget / nights;

  /// Whole days from [today] to the start; negative once it has started.
  int daysUntil(DateTime today) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final day = DateTime(today.year, today.month, today.day);
    return start.difference(day).inDays;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'status': status.name,
    if (notes != null) 'notes': notes,
    if (rating != null) 'rating': rating,
  };

  /// The body of a POST: the server assigns the id.
  Map<String, dynamic> toCreateJson() => toJson()..remove('id');

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    TripStatus? status,
    String? notes,
    int? rating,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    countryName: countryName ?? this.countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
  );
}

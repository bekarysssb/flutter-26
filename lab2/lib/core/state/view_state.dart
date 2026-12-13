import '../api/api_exception.dart';

/// What a list screen can be in. Sealed so the screen's `switch` must cover
/// every case (R17, R21). "Empty" is `Loaded` with no items — the view
/// decides how to show it.
sealed class ViewState<T> {
  const ViewState();
}

final class Loading<T> extends ViewState<T> {
  const Loading();
}

final class Failed<T> extends ViewState<T> {
  const Failed(this.error);

  final ApiException error;
}

final class Loaded<T> extends ViewState<T> {
  const Loaded(this.items, {this.savedAt});

  final List<T> items;

  /// Set only when the items came from the offline cache (R30).
  final DateTime? savedAt;

  bool get isStale => savedAt != null;
}

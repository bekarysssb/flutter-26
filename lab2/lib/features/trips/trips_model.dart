import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/view_state.dart';
import 'trip.dart';
import 'trip_repository.dart';

/// State of the collection (R17). Create / update / delete wait for the
/// server and then apply its answer (R23) — never a local guess. Failures of
/// those three are thrown to the caller, which decides how to show them.
class TripsModel extends ChangeNotifier {
  TripsModel(this._repo);

  final TripRepository _repo;

  ViewState<Trip> _state = const Loading();
  ViewState<Trip> get state => _state;

  bool _disposed = false;

  /// The server's list, as received.
  List<Trip> get _items => switch (_state) {
    Loaded(:final items) => items,
    Loading() || Failed() => const [],
  };

  /// For the navigation badge (watched through `select`, R18).
  int get count => _items.length;

  /// Sorted by start date into a new list: the server order is never
  /// mutated in place (R16).
  List<Trip> get byStartDate =>
      [..._items]..sort((a, b) => a.startDate.compareTo(b.startDate));

  Future<void> load({bool showSpinner = true}) async {
    if (showSpinner) _set(const Loading());
    try {
      _set(Loaded(await _repo.getAll()));
    } on ApiException catch (e) {
      _set(Failed(e));
    }
  }

  /// Throws ApiException; on success the list shows the saved trip.
  Future<Trip> create(Trip trip) async {
    final saved = await _repo.create(trip);
    _set(Loaded([..._items, saved]));
    return saved;
  }

  Future<Trip> update(Trip trip) async {
    final saved = await _repo.update(trip);
    _set(Loaded([for (final t in _items) t.id == saved.id ? saved : t]));
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _set(
      Loaded([
        for (final t in _items)
          if (t.id != id) t,
      ]),
    );
  }

  void _set(ViewState<Trip> next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

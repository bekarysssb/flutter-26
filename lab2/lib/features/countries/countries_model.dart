import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/view_state.dart';
import 'country.dart';
import 'country_repository.dart';
import 'regions.dart';

/// State of the catalogue list (R17): only data, no widget code. Takes its
/// repository through the constructor.
class CountriesModel extends ChangeNotifier {
  CountriesModel(
    this._repo, {
    String? region,
    this.debounce = const Duration(milliseconds: 400),
  }) : _region = region ?? Regions.all;

  final CountryRepository _repo;
  final Duration debounce;

  ViewState<Country> _state = const Loading();
  ViewState<Country> get state => _state;

  String _query = '';
  String get query => _query;

  String _region;
  String get region => _region;

  Timer? _debounceTimer;

  // Every load gets a number; an answer that arrives after a newer load
  // started is dropped, so a slow "Ja" never overwrites "Japan".
  int _generation = 0;
  bool _disposed = false;

  /// Called on every keystroke: waits [debounce] before asking the API.
  void onQueryChanged(String value) {
    _query = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(load()));
  }

  /// Called on Done: no waiting.
  void submitQuery(String value) {
    _debounceTimer?.cancel();
    _query = value;
    unawaited(load());
  }

  void selectRegion(String value) {
    if (value == _region) return;
    _region = value;
    unawaited(load());
  }

  /// [showSpinner] is false for pull-to-refresh: the list stays visible.
  Future<void> load({bool showSpinner = true}) async {
    final generation = ++_generation;
    if (showSpinner) _set(const Loading());
    try {
      final page = await _repo.search(query: _query, region: _region);
      if (generation != _generation) return;
      _set(Loaded(page.countries, savedAt: page.savedAt));
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _set(Failed(e));
    }
  }

  void _set(ViewState<Country> next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}

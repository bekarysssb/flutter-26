import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

/// Lives only as long as the detail screen (created in the route). It shows
/// the list's preview at once and loads the full country behind it.
class CountryDetailModel extends ChangeNotifier {
  CountryDetailModel(this._repo, Country preview) : _country = preview;

  final CountryRepository _repo;

  Country _country;
  Country get country => _country;

  bool _loading = false;
  bool get loading => _loading;

  ApiException? _error;
  ApiException? get error => _error;

  bool _disposed = false;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final full = await _repo.byCode(_country.code);
      // R12: if the user popped mid-flight, the model is disposed and the
      // answer is dropped here — no notifyListeners on a dead notifier.
      if (_disposed) return;
      _country = full;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
    }
    _loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

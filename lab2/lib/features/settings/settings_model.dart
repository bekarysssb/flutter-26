import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../countries/regions.dart';

/// Small user preferences in shared_preferences (R20). Built from the
/// already-loaded prefs in main.dart, before runApp — so the first frame
/// already has the right theme (no flash of light mode).
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : _darkMode = _prefs.getBool(_darkKey) ?? false,
      _defaultRegion = _prefs.getString(_regionKey) ?? Regions.all,
      _photoPath = _prefs.getString(_photoKey);

  static const _darkKey = 'dark_mode';
  static const _regionKey = 'default_region';
  static const _photoKey = 'photo_path';

  final SharedPreferences _prefs;

  bool _darkMode;
  bool get darkMode => _darkMode;

  String _defaultRegion;
  String get defaultRegion => _defaultRegion;

  /// A file in the documents directory (R32), never in the temp directory.
  String? _photoPath;
  String? get photoPath => _photoPath;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setDefaultRegion(String value) async {
    _defaultRegion = value;
    notifyListeners();
    await _prefs.setString(_regionKey, value);
  }

  Future<void> setPhotoPath(String path) async {
    _photoPath = path;
    notifyListeners();
    await _prefs.setString(_photoKey, path);
  }
}

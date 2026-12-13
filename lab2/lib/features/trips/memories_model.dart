import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "A photo to remember": one photo per trip that is done (added in 1.1.0).
///
/// The photo is a file in the documents directory (R32); this model keeps
/// trip id → file path in shared_preferences. It is local on purpose: the
/// CRUD backend stores JSON, not images, and a path means nothing on
/// another phone anyway.
class MemoriesModel extends ChangeNotifier {
  MemoriesModel(this._prefs);

  static const _prefix = 'memory_photo_';

  final SharedPreferences _prefs;

  String? photoFor(String tripId) => _prefs.getString('$_prefix$tripId');

  /// Replaces the trip's photo; the old file is deleted, not left behind.
  Future<void> setPhoto(String tripId, String path) async {
    final old = photoFor(tripId);
    await _prefs.setString('$_prefix$tripId', path);
    notifyListeners();
    if (old != null && old != path) await _deleteFile(old);
  }

  /// Called when the photo is removed or the trip itself is deleted.
  Future<void> remove(String tripId) async {
    final old = photoFor(tripId);
    if (old == null) return;
    await _prefs.remove('$_prefix$tripId');
    notifyListeners();
    await _deleteFile(old);
  }

  Future<void> _deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}

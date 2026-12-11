import 'package:shared_preferences/shared_preferences.dart';

import 'env.dart';

/// What the running app actually uses. Env.host is the build-time default;
/// in a debug build a tester may override it at runtime (Settings →
/// Developer: API host), and that value lives in shared_preferences.
class AppConfig {
  const AppConfig({required this.host, required this.prefs});

  static const devHostKey = 'dev_api_host';

  /// [allowOverride] is kDebugMode at the call site: a release build never
  /// reads the stored override, even if one is left on the device.
  static AppConfig load(
    SharedPreferences prefs, {
    required bool allowOverride,
  }) {
    final override = allowOverride ? prefs.getString(devHostKey) : null;
    return AppConfig(host: override ?? Env.host, prefs: prefs);
  }

  final String host;
  final SharedPreferences prefs;

  bool get isOverridden => host != Env.host;
}

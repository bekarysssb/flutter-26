import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/app_deps.dart';
import 'core/env.dart';
import 'core/storage/file_json_cache.dart';
import 'core/storage/flutter_secure_store.dart';
import 'core/storage/secure_store.dart';
import 'core/trips_app.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/countries/http_country_repository.dart';
import 'features/settings/photo_service.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/memories_model.dart';

/// The composition root (R19): the only file that names Http… classes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Settings are read before runApp: no flash of the wrong theme (R20).
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsModel(prefs);
  final memories = MemoriesModel(prefs);

  const store = FlutterSecureStore();
  final signedIn = await store.readToken() != null;

  final deps = Env.useFakes
      ? AppDeps.fakes(store: store, settings: settings, memories: memories)
      : await _realDeps(store, settings, memories);

  runApp(TripsApp(deps: deps, signedIn: signedIn));
}

Future<AppDeps> _realDeps(
  SecureStore store,
  SettingsModel settings,
  MemoriesModel memories,
) async {
  final docs = await getApplicationDocumentsDirectory();
  return AppDeps(
    countries: HttpCountryRepository(
      // REST Countries v5 needs its own API key (from env/keys.local.json).
      ApiClient.standard(host: Env.catalogueHost, apiKey: Env.catalogueKey),
      FileJsonCache(docs),
    ),
    trips: HttpTripRepository(
      // Only the collection needs the token.
      ApiClient.standard(host: Env.collectionHost, store: store),
      base: Env.collectionBase,
    ),
    auth: HttpAuthRepository(ApiClient.standard(host: Env.authHost)),
    store: store,
    settings: settings,
    memories: memories,
    photos: PhotoService(),
  );
}

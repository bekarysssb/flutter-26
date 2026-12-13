import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/auth_model.dart';
import '../features/countries/countries_model.dart';
import '../features/countries/country_repository.dart';
import '../features/settings/photo_service.dart';
import '../features/settings/settings_model.dart';
import '../features/trips/memories_model.dart';
import '../features/trips/trip_repository.dart';
import '../features/trips/trips_model.dart';
import 'app_deps.dart';
import 'app_router.dart';
import 'routes.dart';
import 'theme.dart';

/// Providers above MaterialApp, so every route can read them.
class TripsApp extends StatelessWidget {
  const TripsApp({super.key, required this.deps, required this.signedIn});

  final AppDeps deps;

  /// Read from secure storage before runApp: decides the first screen (R28).
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CountryRepository>.value(value: deps.countries),
        Provider<TripRepository>.value(value: deps.trips),
        Provider<PhotoService>.value(value: deps.photos),
        ChangeNotifierProvider<SettingsModel>.value(value: deps.settings),
        ChangeNotifierProvider<MemoriesModel>.value(value: deps.memories),
        ChangeNotifierProvider(create: (_) => AuthModel(deps.auth, deps.store)),
        ChangeNotifierProvider(
          create: (_) => CountriesModel(
            deps.countries,
            region: deps.settings.defaultRegion,
          )..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(deps.trips)..load()),
      ],
      child: Builder(
        builder: (context) {
          final dark = context.select<SettingsModel, bool>((s) => s.darkMode);
          return MaterialApp(
            title: 'Trips',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            initialRoute: signedIn ? Routes.home : Routes.login,
            onGenerateInitialRoutes: AppRouter.onGenerateInitialRoutes,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}

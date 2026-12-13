import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/auth/login_screen.dart';
import '../features/countries/country.dart';
import '../features/countries/country_detail_model.dart';
import '../features/countries/country_detail_screen.dart';
import '../features/countries/country_repository.dart';
import '../features/home/home_shell.dart';
import '../features/settings/about_screen.dart';
import '../features/trips/trip.dart';
import '../features/trips/trip_form_args.dart';
import '../features/trips/trip_form_screen.dart';
import 'routes.dart';

/// Named routes with typed arguments.
abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case Routes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeShell(),
        );
      case Routes.countryDetail:
        final country = settings.arguments;
        if (country is! Country) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          // The detail model lives exactly as long as this route: popping
          // disposes it, and a late answer is dropped (R12).
          builder: (_) => ChangeNotifierProvider(
            create: (context) =>
                CountryDetailModel(context.read<CountryRepository>(), country)
                  ..load(),
            child: const CountryDetailScreen(),
          ),
        );
      case Routes.tripForm:
        final args = settings.arguments;
        if (args is! TripFormArgs) return null;
        // Typed <Trip> so pushNamed<Trip> gets the saved trip back.
        return MaterialPageRoute<Trip>(
          settings: settings,
          builder: (_) => TripFormScreen(args: args),
        );
      case Routes.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
    }
    return null;
  }

  /// One initial route, not the "/" + "/login" pair Flutter builds by
  /// default — so Back on the login screen does not reveal Home.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) => [
    onGenerateRoute(RouteSettings(name: initialRoute)) ??
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
  ];
}

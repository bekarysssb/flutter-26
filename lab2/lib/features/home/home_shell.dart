import 'package:flutter/material.dart';

import '../countries/countries_screen.dart';
import '../settings/settings_screen.dart';
import '../trips/trips_screen.dart';
import 'trips_badge_icon.dart';

/// The signed-in app: three tabs. IndexedStack keeps each tab's scroll
/// position and search text when switching.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CountriesScreen(),
          TripsScreen(onBrowseCountries: () => _select(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Countries',
          ),
          NavigationDestination(
            icon: TripsBadgeIcon(selected: false),
            selectedIcon: TripsBadgeIcon(selected: true),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../countries/regions.dart';
import 'settings_model.dart';
import 'widgets/profile_photo_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final navigator = Navigator.of(context);
    await auth.signOut();
    // Back to login, with nothing left on the stack to go back to (R29).
    unawaited(navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhotoTile(),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (value) =>
                context.read<SettingsModel>().setDarkMode(value),
          ),
          ListTile(
            title: const Text('Default region'),
            subtitle: const Text('Used when the app starts'),
            trailing: DropdownButton<String>(
              value: settings.defaultRegion,
              items: [
                for (final region in Regions.values)
                  DropdownMenuItem(value: region, child: Text(region)),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsModel>().setDefaultRegion(value);
                }
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

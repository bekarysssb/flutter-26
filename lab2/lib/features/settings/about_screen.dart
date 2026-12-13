import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Which build is this? Version, mode, environment and hosts (R41).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // A field, not a call in build: build may run many times.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: Text(
                  '$version · $_mode · ${Env.name}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: const Text('version (build) · mode · environment'),
              ),
              const Divider(),
              const ListTile(
                title: Text('Catalogue host'),
                subtitle: Text(Env.catalogueHost),
              ),
              const ListTile(
                title: Text('Collection host'),
                subtitle: Text('${Env.collectionHost}${Env.collectionBase}'),
              ),
              const ListTile(
                title: Text('Auth host'),
                subtitle: Text(Env.authHost),
              ),
              if (Env.useFakes)
                const ListTile(
                  title: Text('Data'),
                  subtitle: Text('fakes — no network'),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Trips',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

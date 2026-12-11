import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/app_config.dart';
import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // A field, not a call inside build: build may run many times.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final config = context.read<AppConfig>();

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
                  '$version · $_mode · ${Env.name} · ${Env.host}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: const Text('version (build) · mode · env · host'),
              ),
              const Divider(),
              ListTile(title: const Text('Version'), trailing: Text(version)),
              const ListTile(title: Text('Build mode'), trailing: Text(_mode)),
              const ListTile(
                title: Text('Environment'),
                trailing: Text(Env.name),
              ),
              const ListTile(title: Text('API host'), trailing: Text(Env.host)),
              if (Env.useFakes)
                const ListTile(
                  title: Text('Data'),
                  trailing: Text('fakes — no network'),
                ),
              if (config.isOverridden)
                ListTile(
                  title: const Text('Host override (debug)'),
                  trailing: Text(config.host),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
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

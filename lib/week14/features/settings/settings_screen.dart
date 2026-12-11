import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_config.dart';
import '../../core/env.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final config = context.read<AppConfig>();
    final saved = config.prefs.getString(AppConfig.devHostKey);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          // Tree-shaken out of release builds: kDebugMode is a const false there.
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode_outlined),
              title: const Text('Developer: API host'),
              subtitle: Text(saved ?? '${Env.host} (default)'),
              onTap: _pickHost,
            ),
        ],
      ),
    );
  }

  Future<void> _pickHost() async {
    final prefs = context.read<AppConfig>().prefs;
    final result = await showDialog<_HostChoice>(
      context: context,
      builder: (_) => _HostDialog(
        initial: prefs.getString(AppConfig.devHostKey) ?? Env.host,
      ),
    );
    if (result == null) return;

    if (result.reset) {
      await prefs.remove(AppConfig.devHostKey);
    } else {
      await prefs.setString(AppConfig.devHostKey, result.host);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved. Restart the app to use the new host.'),
      ),
    );
  }
}

class _HostChoice {
  const _HostChoice(this.host, {this.reset = false});
  final String host;
  final bool reset;
}

class _HostDialog extends StatefulWidget {
  const _HostDialog({required this.initial});
  final String initial;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API host'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'example.com or 10.0.2.2:8080',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(context, const _HostChoice('', reset: true)),
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final host = _controller.text.trim();
            if (host.isEmpty) return;
            Navigator.pop(context, _HostChoice(host));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app_config.dart';
import '../settings/settings_screen.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<UsersModel>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: switch (state) {
        UsersLoading() => const Center(child: CircularProgressIndicator()),
        UsersError(:final error) => _ErrorView(error: error),
        UsersEmpty() => const Center(child: Text('No users yet')),
        UsersData(:final users) => RefreshIndicator(
          onRefresh: context.read<UsersModel>().load,
          child: ListView.separated(
            itemCount: users.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final u = users[i];
              return ListTile(
                leading: CircleAvatar(child: Text(u.name[0])),
                title: Text(u.name),
                subtitle: Text('${u.email} · ${u.company}'),
              );
            },
          ),
        ),
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  final ApiException error;

  @override
  Widget build(BuildContext context) {
    final offline = error is NetworkException || error is TimeoutApiException;
    final host = context.read<AppConfig>().host;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              offline ? Icons.cloud_off_outlined : Icons.error_outline,
              size: 56,
            ),
            const SizedBox(height: 12),
            Text(
              offline ? 'You are offline' : 'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            // One line that says why: the message and the host we tried.
            Text('${error.message} · $host', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: context.read<UsersModel>().load,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

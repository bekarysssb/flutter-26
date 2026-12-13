import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../country.dart';

/// Links out of the app through url_launcher, with the bool checked (R27).
class CountryLinks extends StatelessWidget {
  const CountryLinks({super.key, required this.country});

  final Country country;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maps = country.mapsUrl;
    // The API sends a Wikipedia link; build one only when it does not.
    final wikiUrl = country.wikipediaUrl;
    final wiki = wikiUrl != null
        ? Uri.parse(wikiUrl)
        : Uri.https(
            'en.wikipedia.org',
            '/wiki/${country.name.common.replaceAll(' ', '_')}',
          );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (maps != null)
          OutlinedButton.icon(
            onPressed: () => _open(context, Uri.parse(maps)),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Google Maps'),
          ),
        OutlinedButton.icon(
          onPressed: () => _open(context, wiki),
          icon: const Icon(Icons.public),
          label: const Text('Wikipedia'),
        ),
      ],
    );
  }
}

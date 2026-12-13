import 'package:flutter/material.dart';

import '../country.dart';

/// The nested objects of the detail response, rendered (R27): currencies
/// and languages come from maps of objects.
class CountryFacts extends StatelessWidget {
  const CountryFacts({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final area = country.area;
    final density = country.density;
    final facts = <(String, String)>[
      ('Capital', country.capital ?? '—'),
      ('Region', [country.region, ?country.subregion].join(' · ')),
      ('Population', country.populationLabel),
      if (area != null) ('Area', '${area.toStringAsFixed(0)} km²'),
      if (density != null) ('Density', '${density.toStringAsFixed(1)} per km²'),
      if (country.currencies.isNotEmpty)
        ('Currency', country.currencies.map((c) => c.label).join(', ')),
      if (country.languages.isNotEmpty)
        ('Languages', country.languages.values.join(', ')),
    ];

    return Column(
      children: [
        for (final (label, value) in facts)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Text(value, textAlign: TextAlign.end),
            ),
          ),
      ],
    );
  }
}

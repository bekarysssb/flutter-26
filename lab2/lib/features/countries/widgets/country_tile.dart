import 'package:flutter/material.dart';

import '../country.dart';
import 'country_flag.dart';

class CountryTile extends StatelessWidget {
  const CountryTile({super.key, required this.country, required this.onTap});

  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CountryFlag(
          url: country.flagUrl,
          semanticLabel: country.flagAlt,
          width: 56,
          height: 36,
        ),
      ),
      title: Text(country.name.common),
      subtitle: Text(
        '${country.capital ?? '—'} · ${country.region} · ${country.populationLabel}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

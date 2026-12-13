import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../country.dart';
import 'country_card.dart';
import 'country_tile.dart';

/// A list on a phone, a grid from 600 px (R27).
class CountriesList extends StatelessWidget {
  const CountriesList({super.key, required this.countries});

  final List<Country> countries;

  void _open(BuildContext context, Country country) =>
      Navigator.of(context).pushNamed(Routes.countryDetail, arguments: country);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              childAspectRatio: 1,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: countries.length,
            itemBuilder: (context, i) => CountryCard(
              country: countries[i],
              onTap: () => _open(context, countries[i]),
            ),
          );
        }
        return ListView.builder(
          // RefreshIndicator needs a scrollable even when the list is short.
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: countries.length,
          itemBuilder: (context, i) => CountryTile(
            country: countries[i],
            onTap: () => _open(context, countries[i]),
          ),
        );
      },
    );
  }
}

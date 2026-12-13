import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../countries_model.dart';
import '../regions.dart';

class RegionChips extends StatelessWidget {
  const RegionChips({super.key});

  @override
  Widget build(BuildContext context) {
    // select: the chips rebuild when the region changes, not on every
    // loading/data change of the list below (R18).
    final selected = context.select<CountriesModel, String>((m) => m.region);
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final region in Regions.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(region),
                selected: region == selected,
                onSelected: (_) =>
                    context.read<CountriesModel>().selectRegion(region),
              ),
            ),
        ],
      ),
    );
  }
}

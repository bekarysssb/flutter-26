import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/trips_model.dart';

/// The number of trips on the navigation icon.
class TripsBadgeIcon extends StatelessWidget {
  const TripsBadgeIcon({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // select, not watch (R18): this small widget rebuilds only when the
    // count changes — not when the list goes loading → loaded with the same
    // number of trips, and not when one trip is edited.
    final count = context.select<TripsModel, int>((m) => m.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.luggage : Icons.luggage_outlined),
    );
  }
}

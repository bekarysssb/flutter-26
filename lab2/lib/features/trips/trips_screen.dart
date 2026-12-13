import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/view_state.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trips_model.dart';
import 'widgets/trips_list.dart';

/// The collection: the same four states as the catalogue, through the same
/// shared views (R21).
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.onBrowseCountries});

  /// Switches the bottom navigation to the catalogue.
  final VoidCallback onBrowseCountries;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      body: switch (model.state) {
        Loading() => const LoadingView(),
        Failed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<TripsModel>().load(),
        ),
        Loaded(:final items) when items.isEmpty => EmptyView(
          icon: Icons.luggage_outlined,
          message: 'No trips yet. Pick a country to plan your first one.',
          actionLabel: 'Browse countries',
          onAction: onBrowseCountries,
        ),
        Loaded() => RefreshIndicator(
          onRefresh: () => context.read<TripsModel>().load(showSpinner: false),
          child: TripsList(trips: model.byStartDate),
        ),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../trip.dart';
import '../trip_form_args.dart';
import '../memories_model.dart';
import '../trips_model.dart';
import 'trip_tile.dart';

class TripsList extends StatelessWidget {
  const TripsList({super.key, required this.trips});

  final List<Trip> trips;

  Future<void> _edit(BuildContext context, Trip trip) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context)
        .pushNamed<Trip>(Routes.tripForm, arguments: TripFormArgs.edit(trip));
    if (saved == null || !context.mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text('Trip updated')));
  }

  /// Asks first (R23); the row disappears only after the server agreed.
  Future<void> _delete(BuildContext context, Trip trip) async {
    final model = context.read<TripsModel>();
    final memories = context.read<MemoriesModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete the trip to ${trip.countryName}?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await model.delete(trip.id);
      await memories.remove(trip.id); // only after the server agreed
      messenger.showSnackBar(const SnackBar(content: Text('Trip deleted')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorText(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: trips.length,
      itemBuilder: (context, i) => TripTile(
        trip: trips[i],
        onEdit: () => _edit(context, trips[i]),
        onDelete: () => _delete(context, trips[i]),
      ),
    );
  }
}

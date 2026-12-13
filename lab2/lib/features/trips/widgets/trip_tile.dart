import 'package:flutter/material.dart';

import '../../../core/format/date.dart';
import '../trip.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dates = '${formatDate(trip.startDate)} – ${formatDate(trip.endDate)}';
    final rating = trip.rating;
    final code = trip.countryCode;
    final initials = code.length > 2 ? code.substring(0, 2) : code;
    return ListTile(
      leading: CircleAvatar(child: Text(initials)),
      title: Text(trip.countryName),
      subtitle: Text(
        '$dates · ${trip.nights} nights · ${trip.status.label}'
        '${rating == null ? '' : ' · ${'★' * rating}'}',
      ),
      onTap: onEdit,
      trailing: PopupMenuButton<String>(
        tooltip: 'Actions',
        onSelected: (value) {
          if (value == 'delete') {
            onDelete();
          } else {
            onEdit();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/format/date.dart';
import '../memories_model.dart';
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
    // select: this row rebuilds only when its own photo changes (R18).
    final photo = context.select<MemoriesModel, String?>(
      (m) => m.photoFor(trip.id),
    );
    return ListTile(
      leading: CircleAvatar(
        foregroundImage: photo == null ? null : FileImage(File(photo)),
        onForegroundImageError: photo == null ? null : (_, _) {},
        child: Text(initials),
      ),
      title: Text(trip.countryName),
      subtitle: Text(
        '$dates · ${trip.nightsLabel} · ${trip.status.label}'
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

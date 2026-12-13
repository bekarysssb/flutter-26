import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../settings/photo_result.dart';
import '../../settings/photo_service.dart';
import '../../settings/widgets/camera_blocked_dialog.dart';
import '../memories_model.dart';
import '../trip.dart';

/// "The warmest photo from `country`" for a trip that is done (1.1.0).
/// The photo is saved at once: it does not wait for the form's Save.
class MemoryPhotoCard extends StatelessWidget {
  const MemoryPhotoCard({super.key, required this.trip});

  final Trip trip;

  Future<void> _pick(BuildContext context, {required bool fromCamera}) async {
    final service = context.read<PhotoService>();
    final memories = context.read<MemoriesModel>();
    final messenger = ScaffoldMessenger.of(context);
    final name = 'memory_${trip.id}';

    final result = fromCamera
        ? await service.takePhoto(name: name)
        : await service.pickFromGallery(name: name);
    switch (result) {
      case PhotoTaken(:final path):
        await memories.setPhoto(trip.id, path);
      case PhotoCancelled():
        break;
      case PhotoDenied():
        messenger.showSnackBar(
          const SnackBar(content: Text('Camera access is needed for a photo.')),
        );
      case PhotoPermanentlyDenied():
        if (!context.mounted) return;
        await showCameraBlockedDialog(context, service);
    }
  }

  @override
  Widget build(BuildContext context) {
    // select: rebuilds only when this trip's photo changes (R18).
    final path = context.select<MemoriesModel, String?>(
      (m) => m.photoFor(trip.id),
    );
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (path != null)
            Image.file(
              File(path),
              height: 220,
              fit: BoxFit.cover,
              // A file deleted outside the app: show the empty state instead.
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              path == null
                  ? 'Add the warmest photo from ${trip.countryName}'
                  : 'A photo to remember ${trip.countryName}',
              style: text.titleMedium,
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              if (path != null)
                TextButton(
                  onPressed: () =>
                      context.read<MemoriesModel>().remove(trip.id),
                  child: const Text('Remove'),
                ),
              TextButton.icon(
                onPressed: () => _pick(context, fromCamera: true),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
              TextButton.icon(
                onPressed: () => _pick(context, fromCamera: false),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(path == null ? 'Gallery' : 'Change'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

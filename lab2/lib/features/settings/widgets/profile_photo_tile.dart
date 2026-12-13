import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../photo_result.dart';
import '../photo_service.dart';
import '../settings_model.dart';

/// The profile photo and the camera permission flow (R31).
class ProfilePhotoTile extends StatelessWidget {
  const ProfilePhotoTile({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final service = context.read<PhotoService>();
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await service.takePhoto();
    switch (result) {
      case PhotoTaken(:final path):
        await settings.setPhotoPath(path);
      case PhotoCancelled():
        break; // closing the camera is a choice, not an error
      case PhotoDenied():
        messenger.showSnackBar(
          const SnackBar(content: Text('Camera access is needed for a photo.')),
        );
      case PhotoPermanentlyDenied():
        if (!context.mounted) return;
        await _offerSettings(context, service);
    }
  }

  // permanentlyDenied → our dialog → the system settings page.
  Future<void> _offerSettings(BuildContext context, PhotoService service) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera is blocked'),
        content: const Text(
          'You turned the camera off for this app. You can allow it in the '
          'system settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await service.openSystemSettings();
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsModel, String?>((s) => s.photoPath);
    return ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        radius: 32,
        foregroundImage: path == null ? null : FileImage(File(path)),
        // A deleted file falls back to the icon instead of crashing.
        onForegroundImageError: path == null ? null : (_, _) {},
        child: const Icon(Icons.person, size: 32),
      ),
      title: const Text('Profile photo'),
      subtitle: const Text('Taken with the camera, kept on this phone'),
      trailing: IconButton(
        tooltip: 'Take photo',
        icon: const Icon(Icons.photo_camera_outlined),
        onPressed: () => _takePhoto(context),
      ),
    );
  }
}

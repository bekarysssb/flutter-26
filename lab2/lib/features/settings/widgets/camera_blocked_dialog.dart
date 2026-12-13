import 'package:flutter/material.dart';

import '../photo_service.dart';

/// permanentlyDenied → this dialog → the system settings page (R31).
/// Shared by the profile photo and the trip memory photo.
Future<void> showCameraBlockedDialog(
  BuildContext context,
  PhotoService service,
) async {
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

import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_result.dart';

/// Camera permission + image_picker + a durable copy (R31, R32). Returns a
/// PhotoResult; the screen decides what to show for each.
class PhotoService {
  PhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Asks for the camera at the moment of the tap, not at app start.
  Future<PhotoResult> takePhoto() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) return const PhotoPermanentlyDenied();
    if (!status.isGranted && !status.isLimited) return const PhotoDenied();

    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null) return const PhotoCancelled();

    // image_picker writes to a cache folder the OS may clear: copy it to
    // the documents directory so the photo survives (R32).
    final dir = await getApplicationDocumentsDirectory();
    final name = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$name');
    return PhotoTaken(saved.path);
  }

  Future<bool> openSystemSettings() => openAppSettings();
}

/// Every way taking a profile photo can end (R31). Sealed: the screen's
/// switch must handle each one.
sealed class PhotoResult {
  const PhotoResult();
}

final class PhotoTaken extends PhotoResult {
  const PhotoTaken(this.path);

  /// A copy in the documents directory.
  final String path;
}

/// The user closed the camera without a photo.
final class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

/// The user said No this time; we may ask again later.
final class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

/// "Don't ask again" — only the system settings can change it now.
final class PhotoPermanentlyDenied extends PhotoResult {
  const PhotoPermanentlyDenied();
}

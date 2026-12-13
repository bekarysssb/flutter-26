# Packages (R33)

One verdict per package. Fill the points, date and dependencies from each package's page on pub.dev when you add it (pubspec.lock is committed).

| Package | Publisher | Latest release | Platforms | Points | Dependencies | Verdict |
|---|---|---|---|---|---|---|
| http | dart.dev | TODO | all | TODO | TODO | The Dart team's own client; `MockClient` makes the API layer testable offline. |
| provider | dash-overflow.net | TODO | all | TODO | TODO | The state approach taught in the course; `watch` / `read` / `select` are all we need. |
| shared_preferences | flutter.dev | TODO | all | TODO | TODO | First-party; right for small settings (dark mode, default region, photo path), not for secrets. |
| flutter_secure_storage | steenbakker.dev | TODO | android, ios, … | TODO | TODO | Keychain / encrypted storage for the token; the standard choice. |
| path_provider | flutter.dev | TODO | all | TODO | TODO | First-party; gives the documents directory for the cache and the photo. |
| image_picker | flutter.dev | TODO | android, ios, … | TODO | TODO | First-party camera access; returns null on Cancel, which we handle. |
| permission_handler | baseflow.com | TODO | android, ios, … | TODO | TODO | Gives every permission status, including permanentlyDenied → openAppSettings(). |
| url_launcher | flutter.dev | TODO | all | TODO | TODO | First-party; opens https links and returns a bool we check. |
| package_info_plus | fluttercommunity.dev | TODO | all | TODO | TODO | Version and build number for the About screen. |
| flutter_launcher_icons (dev) | fluttercommunity.dev | TODO | — | TODO | TODO | Generates the adaptive icon files once; not shipped in the app. |
| flutter_native_splash (dev) | TODO | TODO | — | TODO | TODO | Generates the native and Android 12 splash; not shipped in the app. |

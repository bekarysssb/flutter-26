# Users — a Flutter REST client

Practice 14 (Ship It): the users app as a signed, versioned Android release.
Earlier practices live in `lib/weekNN/` and `lib/lab01/`; `lib/main.dart` starts Practice 14.

## Run it

```
flutter pub get
flutter run                                                        # defaults: local · jsonplaceholder.typicode.com
flutter run --dart-define=USE_FAKES=true                           # no network at all, two fake users
flutter run --dart-define-from-file=env/local.json                 # local environment
flutter build apk --release --dart-define-from-file=env/prod.json  # production release
```

Full release build (what is attached to the GitHub Release):

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Structure

- `lib/week14/core/env.dart` — the only file that calls `fromEnvironment`
- `lib/week14/core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, sealed `ApiException`
- `lib/week14/features/users/` — model, `UserRepository` (HTTP + fake), `UsersModel`, screen with loading · error · empty · data
- `lib/week14/features/settings/` — Settings, About (version · mode · env · host · licences), debug-only host switch
- `test/widget_test.dart` — model, error mapping, one widget test

## Pre-release checklist

> Sync the wording with the lecture slide — the 14 boxes below are reconstructed from the practice brief.

- [ ] 1. `applicationId` is `kz.bekarys.users` (reverse-domain, not `com.example`) — proof: `android/app/build.gradle.kts`
- [ ] 2. Version bumped in `pubspec.yaml` only; Gradle reads `flutter.versionCode` / `flutter.versionName` — proof: About shows `1.0.1 (2)`
- [ ] 3. `.gitignore` covers `*.jks`, `*.keystore`, `android/key.properties` before the key existed — proof: commit `…`
- [ ] 4. Release signed with my upload key, not the debug key — proof: `keytool -printcert` in NOTES.md
- [ ] 5. Keystore backed up off this laptop — proof: NOTES.md (location, not password)
- [ ] 6. No secret ever committed — proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [ ] 7. Host comes from `--dart-define-from-file=env/prod.json`, not an edited file — proof: About shows `prod`
- [ ] 8. `INTERNET` permission in the main `AndroidManifest.xml` — proof: the file
- [ ] 9. Own launcher icon, adaptive on Android — proof: `assets/icon/`, home-screen screenshot
- [ ] 10. Own splash, Android 12 included — proof: cold start on an Android 12+ device
- [ ] 11. Display name "Users" on Android and iOS — proof: `AndroidManifest.xml`, `Info.plist`
- [ ] 12. Built with `--obfuscate --split-debug-info`; symbols archived with the APK — proof: `releases/1.0.1+2/`
- [ ] 13. Installed from the file on a real phone over mobile data; offline, permission-denied and rotation checked — proof: `screenshot_about_release.png`
- [ ] 14. `flutter analyze` 0 issues, `dart format .` clean, `flutter test` green — proof: terminal output

![About screen on a real phone](screenshot_about_release.png)
![GitHub Release](screenshot_release_page.png)

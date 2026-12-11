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

Screenshots for every check are in [`docs/p14/`](docs/p14/).

- [x] 1. `applicationId` is `kz.bekarys.users` (reverse-domain, not `com.example`) — proof: `android/app/build.gradle.kts`
- [x] 2. Version bumped in `pubspec.yaml` only (`1.0.1+2`); Gradle reads `flutter.versionCode` / `flutter.versionName` — proof: Release title `1.0.1+2`, `screenshot_about_release.png`
- [x] 3. `.gitignore` covers `*.jks`, `*.keystore`, `android/key.properties` and was committed before the key existed — proof: commit `e41ec02`
- [x] 4. Release signed with my upload key, not the debug key — proof: `apksigner verify --print-certs` in NOTES.md (`CN=Bekarys Sharipbay`)
- [x] 5. Keystore backed up off this laptop (Google Drive) — proof: NOTES.md (location, not password)
- [x] 6. No secret ever committed — proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] 7. Host comes from `--dart-define-from-file=env/prod.json`, not an edited file — proof: `docs/p14/l3_release_prod_about.png` (`release · prod`)
- [x] 8. `INTERNET` permission in the main `AndroidManifest.xml` — proof: removing it gives `docs/p14/l4_no_internet_offline.png`
- [x] 9. Own launcher icon, adaptive on Android, display name "Users" — proof: `docs/p14/l4_icon_name.png`
- [x] 10. Own splash, Android 12 included — proof: `docs/p14/l4_splash.png` (Android 12+ emulator)
- [x] 11. Developer host switch only in debug — proof: `docs/p14/l3_release_no_dev_switch.png`
- [x] 12. Built with `--obfuscate --split-debug-info`; symbols archived with the APK — proof: `releases/1.0.1+2/` (kept out of git)
- [x] 13. Installed from the GitHub Release file on a real phone over mobile data; offline and rotation checked — proof: `screenshot_about_release.png` (`1.0.1 (2002) · release · prod`; 2002 = 1000 × arm64 ABI + 2, see NOTES.md)
- [x] 14. `flutter analyze` 0 issues, `dart format .` clean, `flutter test` green (7 tests) — proof: terminal output

Environment checks: fakes offline `docs/p14/l3_fakes_airplane_about.png`, staging with a non-existent host `docs/p14/l3_staging_offline.png`, a release built with the emulator-only host `docs/p14/l3_broken_host_offline.png`.

![About screen on a real phone](screenshot_about_release.png)
![GitHub Release](screenshot_release_page.png)

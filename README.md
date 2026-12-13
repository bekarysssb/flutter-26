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

The fourteen boxes from Lecture 14. Screenshots for every check are in [`docs/p14/`](docs/p14/).

**Identity and version**

- [x] 1. applicationId is final, reverse-domain: `kz.bekarys.users` — proof: `android/app/build.gradle.kts`
- [x] 2. Version name bumped (`1.0.0` → `1.0.1`), `+N` bumped (`+1` → `+2`); Gradle reads `flutter.versionCode` / `flutter.versionName` — proof: `pubspec.yaml`, Release `1.0.1+2`
- [x] 3. App name and icon are mine: "Users", adaptive icon — proof: `docs/p14/l4_icon_name.png`
- [x] 4. Splash configured for Android 12+ — proof: `docs/p14/l4_splash.png`, `flutter_native_splash.android_12` in `pubspec.yaml`

**Code and config**

- [x] 5. `flutter analyze` 0, `dart format .` clean, `flutter test` green (7 tests) — proof: terminal output
- [x] 6. No `print()` in the shipped app; the only debug-only code is gated by `kDebugMode` — proof: `grep -rn "print(" lib/week14` is empty
- [x] 7. No secrets in code or repo; keystore and `key.properties` gitignored, `env/*.local.json` gitignored — proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` is empty
- [x] 8. Permissions: only `INTERNET`, which the app uses; no runtime permissions, so no iOS usage strings needed — proof: `AndroidManifest.xml`; removing it gives `docs/p14/l4_no_internet_offline.png`
- [x] 9. https only; a 10 s timeout on every request — proof: `ApiClient` uses `Uri.https` and `.timeout(timeout)` (`lib/week14/core/api/api_client.dart`)

**Build and test**

- [x] 10. Release built with the production `--dart-define-from-file=env/prod.json` — proof: `docs/p14/l3_release_prod_about.png` (`release · prod`)
- [x] 11. `--obfuscate` + `--split-debug-info`; symbols archived with the build — proof: `releases/1.0.1+2/` (APK + `symbols/`, kept out of git)
- [x] 12. Installed from the APK on a real phone, on mobile data — proof: `screenshot_about_release.png`
- [x] 13. First launch, offline launch, rotate checked; "a denied permission" does not apply (the app asks for no runtime permission) — proof: offline view `docs/p14/l4_no_internet_offline.png`
- [x] 14. About screen shows the right version and host: `1.0.1 (2002) · release · prod · jsonplaceholder.typicode.com` (2002 = 1000 × arm64 ABI + 2, see NOTES.md) — proof: `screenshot_about_release.png`

Environment checks: fakes offline `docs/p14/l3_fakes_airplane_about.png`, staging with a non-existent host `docs/p14/l3_staging_offline.png`, a release built with the emulator-only host `docs/p14/l3_broken_host_offline.png`.

![About screen on a real phone](screenshot_about_release.png)
![GitHub Release](screenshot_release_page.png)

# Trips — a travel planner in Flutter

Browse every country from a public API, then plan your own trips to them: dates, budget, status, rating and notes, saved on a CRUD backend. Works offline from a cache, and runs with no network at all for the defence.

| ![countries](docs/countries.png) | ![offline](docs/offline.png) |
|---|---|

## Setup (once, after cloning)

This folder is its own Flutter project inside the course repository.

```
cd lab2
flutter create --org kz.bekarys --project-name trips --platforms android,ios .
flutter pub add http provider shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher package_info_plus
flutter pub add --dev flutter_launcher_icons flutter_native_splash
```

`flutter create .` only adds the missing platform folders; it keeps `lib/`, `test/` and `pubspec.yaml`.

## Run it

```
flutter run --dart-define=USE_FAKES=true              # no network: the defence machine
flutter run --dart-define-from-file=env/fakes.json    # the same, from a file
flutter run --dart-define-from-file=env/local.json --dart-define-from-file=env/keys.local.json   # real APIs
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json --dart-define-from-file=env/keys.local.json
```

`env/keys.local.json` is gitignored and holds the REST Countries key: `{"CATALOGUE_KEY": "rc_live_..."}` (free key from restcountries.com/sign-up).

Fake login: any username, password `demo123`. Real login (dummyjson): `emilys` / `emilyspass`.

## Architecture (five lines)

- `lib/features/<countries|trips|auth|settings|home>/`: model, repository (interface + Http + Fake), ChangeNotifier and screens per feature.
- `lib/core/api/`: `ApiClient` with `Uri.https`, a 10 s timeout, the Bearer token from secure storage, and a sealed `ApiException` with 6 subclasses.
- `lib/core/storage/`: token in `flutter_secure_storage`, catalogue cache as files in the documents directory, settings in `shared_preferences`.
- `lib/main.dart` is the only place that chooses Http or Fake; `bash tool/check_layers.sh` prints nothing.
- `flutter test`: 47 tests (models, error mapping with MockClient, cache, ChangeNotifiers, validators, two list widget tests, the auth gate).

## Backends

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | REST Countries v5 (API key) | `https://api.restcountries.com/countries/v5` |
| Collection (CRUD) | MockAPI.io, resource `trips` | `https://6b1e21617933f61bef1bd85b.mockapi.io/api/trips/trips` |
| Login | dummyjson.com | `https://dummyjson.com/auth/login` |

## Quality

```
flutter analyze      → No issues found!
dart format .        → no changes
flutter test         → 47 tests passed
bash tool/check_layers.sh → (empty)
```

## Pre-release checklist (R44)

The fourteen boxes from Lecture 14, each with its proof.

**Identity and version**

- [x] 1. applicationId final and reverse-domain: `kz.bekarys.trips` — proof: `android/app/build.gradle.kts`
- [x] 2. Version bumped in pubspec only: `1.0.0+1` → `1.1.0+2`; Gradle reads `flutter.versionCode` / `flutter.versionName` — proof: `pubspec.yaml`, releases `lab2-v1.0.0` and `lab2-v1.1.0`
- [x] 3. App name and icon are mine: "Trips", adaptive globe icon — proof: `assets/icon/`, `AndroidManifest.xml`, `Info.plist`
- [x] 4. Splash configured for Android 12+ — proof: `flutter_native_splash.android_12` in `pubspec.yaml`

**Code and config**

- [x] 5. `flutter analyze` 0, `dart format .` clean, `flutter test` green (47 tests) — proof: terminal output
- [x] 6. No `print()`; logs only through `log(name: 'api')` behind `kDebugMode` — proof: `bash tool/check_layers.sh` prints nothing
- [x] 7. No secrets in the repo: `key.properties`, `*.jks` and `env/*.local.json` (the REST Countries key) are gitignored — proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties -e keys.local` is empty
- [x] 8. Only the permissions the app uses: `INTERNET`, `CAMERA`; iOS `NSCameraUsageDescription` — proof: `AndroidManifest.xml`, `Info.plist`
- [x] 9. https only (`Uri.https` in `ApiClient`), a 10 s timeout on every request — proof: `lib/core/api/api_client.dart`

**Build and test**

- [x] 10. Release built with `--dart-define-from-file=env/prod.json` (+ the gitignored key file) — proof: About shows `release · prod`
- [x] 11. `--obfuscate` + `--split-debug-info`; symbols archived per version — proof: `releases/1.0.0+1/`, `releases/1.1.0+2/` (kept out of git)
- [ ] 12. Installed from the APK on a real phone, on mobile data — proof: `docs/about_release.png`
- [ ] 13. First launch, offline launch (stale banner), a denied camera permission, rotate (grid) — proof: `docs/offline.png`, `docs/permission_denied.png`
- [ ] 14. About shows the right version and host: `1.1.0 (2002) · release · prod` — proof: `docs/about_release.png`

Signed with my upload key, not the debug key (R40) — proof: `docs/signing.md`.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything (solo Lab 2) | Bekarys Sharipbay | — |

## Decisions

1. Countries come from REST Countries because its items have nested objects (names, codes, flag, capitals, currencies, languages, links). In December 2026 it shut down v3.1 and moved to v5 with an API key; the app showed BadResponseException until the move, which is exactly what the error layer is for. — Bekarys
2. Search goes through the API's own `q` parameter, with the region filter in the same request; a 404 means "no match" and is shown as the empty state, not as an error. — Bekarys
3. The free tier answers at most 100 countries per request, so the full list is fetched page by page while `meta.more` is true (capped at 5 pages). — Bekarys
4. Each catalogue load gets a generation number, so a slow answer to an old query can never overwrite a newer one. — Bekarys
5. Only the unfiltered region lists are cached; a search offline shows the honest offline view, because a cached search would be a guess. — Bekarys
6. The collection waits for the server on create, update and delete, and the list shows the server's answer; nothing is updated optimistically. — Bekarys
7. `ApiClient` checks the expected 2xx (201 on create, 200 on update, 200/204 on delete), so a backend that answers 200 to a create is caught. — Bekarys
8. Models read numbers as `num` through a small `JsonFields` extension, which throws a `FieldError` naming the field; repositories turn it into `BadResponseException`. — Bekarys
9. The country detail has its own ChangeNotifier created in the route, so leaving the screen disposes it and a late answer is dropped. — Bekarys
10. The API key lives in a gitignored `env/keys.local.json`, passed as a second `--dart-define-from-file`; ApiClient sends it as a Bearer header and never logs it. — Bekarys
11. Memory photos stay on the phone (a file in the documents directory, its path in shared_preferences by trip id): MockAPI stores JSON, not images; deleting a trip deletes its photo only after the server agreed. — Bekarys
12. Sealed hierarchies (`ApiException`, `ViewState`, `PhotoResult`) stay in one file each, because Dart requires a sealed class and its subclasses to share a library. — Bekarys

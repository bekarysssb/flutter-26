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
flutter run --dart-define-from-file=env/local.json    # real APIs
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Fake login: any username, password `demo123`. Real login (dummyjson): `emilys` / `emilyspass`.

## Architecture (five lines)

- `lib/features/<countries|trips|auth|settings|home>/`: model, repository (interface + Http + Fake), ChangeNotifier and screens per feature.
- `lib/core/api/`: `ApiClient` with `Uri.https`, a 10 s timeout, the Bearer token from secure storage, and a sealed `ApiException` with 6 subclasses.
- `lib/core/storage/`: token in `flutter_secure_storage`, catalogue cache as files in the documents directory, settings in `shared_preferences`.
- `lib/main.dart` is the only place that chooses Http or Fake; `bash tool/check_layers.sh` prints nothing.
- `flutter test`: 39 tests (models, error mapping with MockClient, cache, ChangeNotifiers, validators, two list widget tests, the auth gate).

## Backends

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | restcountries.com v3.1 | `https://restcountries.com/v3.1` |
| Collection (CRUD) | MockAPI.io, resource `trips` | `https://<id>.mockapi.io/api/v1/trips` |
| Login | dummyjson.com | `https://dummyjson.com/auth/login` |

## Quality

```
flutter analyze      → No issues found!
dart format .        → no changes
flutter test         → 39 tests passed
bash tool/check_layers.sh → (empty)
```

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything (solo Lab 2) | Bekarys Sharipbay | — |

## Decisions

1. Countries come from restcountries.com because it needs no key and its items have nested objects (name, flags, currencies, languages). — Bekarys
2. Search goes through `/v3.1/name/{query}`; a 404 from that endpoint means "no match" and is shown as the empty state, not as an error. — Bekarys
3. When a search is active, the region filter is applied to the short search result; the full list is never downloaded just to filter it. — Bekarys
4. Each catalogue load gets a generation number, so a slow answer to an old query can never overwrite a newer one. — Bekarys
5. Only the unfiltered region lists are cached; a search offline shows the honest offline view, because a cached search would be a guess. — Bekarys
6. The collection waits for the server on create, update and delete, and the list shows the server's answer; nothing is updated optimistically. — Bekarys
7. `ApiClient` checks the expected 2xx (201 on create, 200 on update, 200/204 on delete), so a backend that answers 200 to a create is caught. — Bekarys
8. Models read numbers as `num` through a small `JsonFields` extension, which throws a `FieldError` naming the field; repositories turn it into `BadResponseException`. — Bekarys
9. The country detail has its own ChangeNotifier created in the route, so leaving the screen disposes it and a late answer is dropped. — Bekarys
10. Sealed hierarchies (`ApiException`, `ViewState`, `PhotoResult`) stay in one file each, because Dart requires a sealed class and its subclasses to share a library. — Bekarys

# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Each version matches a GitHub Release with the arm64 APK.

## [Unreleased]

## [1.1.0] — 2026-12-13

GitHub Release `lab2-v1.1.0`. A new feature, so a minor version (semver).

### Added
- A photo to remember: a trip that is done gets the warmest photo from that country, from the gallery or the camera. Kept on the phone (documents directory + shared_preferences); it replaces the initials in the trips list and is deleted with the trip.

### Fixed
- A one-night trip said "1 nights"; the label is now derived in the model (`Trip.nightsLabel`) and tested.

## [1.0.0] — 2026-12-13

GitHub Release `lab2-v1.0.0`.

### Added
- Countries from restcountries.com: search through the API, region filter, list → grid at 600 px, detail with currencies, languages and map links.
- Offline cache of the country lists, with a "saved 2 h ago" banner.
- My trips on MockAPI: create, edit, delete (asks first), four states.
- Trip form: date pickers, end-after-start rule, budget, status and rating dropdowns, unsaved-changes guard.
- Sign-in with the token in secure storage; the app opens signed in after a restart.
- Settings: dark mode, default region, profile photo with the camera permission flow; About screen.
- `--dart-define=USE_FAKES=true` runs the whole app with no network.
- Catalogue on REST Countries v5 with an API key and paging (v3.1 was shut down); ratings outside 1–5 from the server are ignored.

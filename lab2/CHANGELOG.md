# Changelog

Format: [Keep a Changelog](https://keepachangelog.com). Each version matches a GitHub Release with the arm64 APK.

## [Unreleased]

## [1.0.1] — TODO date

### Fixed
- TODO: the first fix after v1.0.0 (the patch bump the release needs).

## [1.0.0] — TODO date

### Added
- Countries from restcountries.com: search through the API, region filter, list → grid at 600 px, detail with currencies, languages and map links.
- Offline cache of the country lists, with a "saved 2 h ago" banner.
- My trips on MockAPI: create, edit, delete (asks first), four states.
- Trip form: date pickers, end-after-start rule, budget, status and rating dropdowns, unsaved-changes guard.
- Sign-in with the token in secure storage; the app opens signed in after a restart.
- Settings: dark mode, default region, profile photo with the camera permission flow; About screen.
- `--dart-define=USE_FAKES=true` runs the whole app with no network.

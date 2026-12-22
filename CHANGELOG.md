# Changelog

All notable changes to ShowLog. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versions follow `version:` in `pubspec.yaml`.

## [1.0.0] — 2026-12-23

### Added
- Seven screens: Login, Shows (catalogue), Show details, Watchlist, Entry form, Settings, About.
- A TVmaze catalogue with infinite scroll over the API's pages and search-as-you-type with a 500 ms debounce.
- An offline file cache for the catalogue, with the banner "Offline — saved N min ago".
- Show details with the nested network and the seasons; "Open on TVmaze" and "Official site".
- A watchlist on MockAPI.io with create, edit and delete (delete asks first), status filter chips, and progress per show.
- The join of watchlist entries with TVmaze shows (`ShowWithEntry`).
- An entry form with cross-field validation (watched ≤ total; "Completed" means all episodes) and a guard against leaving with unsaved changes.
- Login gate with the token in secure storage; a 401 signs out and returns to Login.
- Dark mode, a default watchlist filter and a camera profile photo, all kept after a restart.
- Fake mode (`--dart-define=USE_FAKES=true`) for every screen, with no network.
- An adaptive icon, an Android 12 splash and the app name "ShowLog".
- A release build signed with our own keystore, obfuscated, with symbols archived.
- 85 tests and `tool/check_layers.sh`.

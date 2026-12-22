# ShowLog

**A viewer finds a TV show in the public TVmaze catalogue, adds it to a personal watchlist and tracks how many episodes they have watched.**

Built with Flutter, Material 3, Provider/ChangeNotifier and `http`, on TVmaze and MockAPI.io. The target is Android; iOS is configured but has not been built.

| Shows | Show details | Watchlist | Entry form |
|---|---|---|---|
| ![](docs/screenshots/catalogue.png) | ![](docs/screenshots/show_detail.png) | ![](docs/screenshots/watchlist.png) | ![](docs/screenshots/entry_form.png) |

More screenshots: [About (release build)](docs/screenshots/about_emulator.png), [offline cache banner](docs/screenshots/offline_cache.png), and the largest system font on [the catalogue](docs/screenshots/largest_font_catalogue.png) and [the form](docs/screenshots/largest_font_form.png).
All were taken from the release APK on the Android emulator with the real APIs.

**Demo account:** `student@example.com` / `student123`. It is also shown on the Login screen.

## Run

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true            # no network at all: the defence mode
flutter run --dart-define-from-file=env/prod.json   # real TVmaze + MockAPI
flutter test                                        # offline
flutter analyze && dart format --output=none --set-exit-if-changed . && bash tool/check_layers.sh
```

## Build (release, signed, obfuscated)

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols/1.0.0 --dart-define-from-file=env/prod.json
```

The APK is at `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.
Signing needs `android/key.properties` and `android/app/upload-keystore.jks`. Both are gitignored; see [docs/keystore.md](docs/keystore.md).
To use your own MockAPI project, copy `env/prod.example.json` to `env/prod.json`, put your host in `WATCHLIST_HOST`, and create the resource `watchlist` with the fields listed in [docs/api_responses.md](docs/api_responses.md).

## Architecture in five lines

1. `lib/features/<catalogue|watchlist|account>/` each have `models/`, `repositories/`, `providers/` and `screens/`. `lib/core/` holds the shared API client, storage and state widgets, and `test/` mirrors `lib/`.
2. A screen talks to a `ChangeNotifier` through Provider (`watch` in build, `read` in callbacks, `select` for the badge). The notifier talks to an abstract repository.
3. `Http…Repository` calls `ApiClient`, the only class that uses `http`. The client takes its host from `Env`, adds the Bearer token from secure storage, times out after 10 s, and turns each status into a sealed `ApiException`.
4. `main.dart` is the composition root: `USE_FAKES` picks `Fake…` or `Http…` repositories, and no other file names an `Http…` class.
5. Every list shows four states through `core/widgets`: loading, error with Retry, empty with an action, and data. The catalogue falls back to a file cache with an offline banner.

## Quality (output on 2026-12-23)

```
$ flutter analyze
No issues found! (ran in 62.9s)
$ dart format --output=none --set-exit-if-changed lib test
Formatted 81 files (0 changed) in 0.15 seconds.
$ bash tool/check_layers.sh
(no output)
$ flutter test
00:13 +85: All tests passed!
```

**Tests: 85**, all offline:
- models: valid JSON, wrong type, nullable and nested fields, round-trip, the join, the validators;
- `ApiClient` with `MockClient`: 401, 404, 4xx, 5xx, `SocketException`, timeout, bad JSON, Bearer token, no host;
- repositories: cache fallback, 404 as the last page, field errors, CRUD;
- every notifier: data, NoConnection, debounce, stale answers, the double-submit guard, delete only after the server;
- widget tests: the catalogue (data, 503 with Retry, empty, two columns at 900 px), the watchlist (503 with Retry, empty, filtered empty, delete confirm), the form (validation, unsaved-changes guard), and the auth gate.

## Team

| Member | Owns |
|---|---|
| Nursnapovyshku | everything (individual project); see [TEAM.md](TEAM.md) |

## Decisions

All decisions are by **Nursnapovyshku**. The full list of 15, each with its rejected alternative, is in **[docs/decisions.md](docs/decisions.md)**.

1. TVmaze is the catalogue because it needs no API key, has its own paging and search, and returns nested objects. — Nursnapovyshku
2. MockAPI.io keeps the watchlist, because a real phone on mobile data can reach it over https. — Nursnapovyshku
3. The catalogue grows through the API itself, with infinite scroll over pages and a 500 ms debounced search, never by filtering on the device. — Nursnapovyshku
4. The join of entries and shows lives in the model `ShowWithEntry.join`, so it is unit-tested. — Nursnapovyshku
5. Each entry stores `showName`, so a row keeps its title when TVmaze is unreachable. — Nursnapovyshku
6. The form pre-fills the total number of episodes from the seasons, and the cross-field rules sit in `EntryValidators`. — Nursnapovyshku
7. Login is local with a demo account, but the token still lives only in secure storage. — Nursnapovyshku
8. A 401 from any request signs out and returns to Login through one callback in `main.dart`. — Nursnapovyshku
9. JSON is read through `JsonRead`, so a bad field becomes a `BadResponseException` that names that field. — Nursnapovyshku
10. The catalogue cache is one JSON file with its save time, used only when there is no connection. — Nursnapovyshku
11. Saving ignores a second tap while a save is running, and a row is removed only after the server confirms the delete. — Nursnapovyshku

Also see [docs/packages.md](docs/packages.md), [docs/requirements.md](docs/requirements.md), [docs/trace.md](docs/trace.md), [docs/keystore.md](docs/keystore.md), [docs/api_responses.md](docs/api_responses.md), the defence notes in Russian in [DEFENCE.md](DEFENCE.md), and [CHANGELOG.md](CHANGELOG.md).

## Demo video

The two-minute recording of the main flow has not been recorded yet. It will be put at `docs/demo.mp4` or linked here.

## Pre-release checklist (14 boxes)

A box is ticked only when its proof exists.

- [x] 1. `flutter analyze`: 0 issues (above)
- [x] 2. `dart format`: no diff (above)
- [x] 3. `tool/check_layers.sh`: empty (above)
- [x] 4. All 85 tests green offline (above)
- [x] 5. `applicationId` is `com.nursnapovyshku.showlog`; minSdk, versionCode and versionName come from `flutter.*` (`android/app/build.gradle.kts`)
- [x] 6. Version `1.0.0+1` in `pubspec.yaml` matches the `CHANGELOG.md` entry
- [x] 7. Signed with our own keystore ([docs/keystore.md](docs/keystore.md)); `key.properties` and `*.jks` are gitignored and were never committed
- [x] 8. Built with `--release --split-per-abi --obfuscate --split-debug-info=build/symbols/1.0.0`
- [x] 9. Symbols archived per version and attached to the GitHub Release (`symbols-1.0.0.zip`)
- [x] 10. Adaptive icon, Android 12 splash and app name "ShowLog"
- [x] 11. Only the INTERNET and CAMERA permissions, plus the https `<queries>` for links; iOS usage strings in `Info.plist`
- [x] 12. `env/prod.json` is complete; About shows the version, build mode, data mode, environment and both hosts ([screenshot](docs/screenshots/about_emulator.png))
- [ ] 13. Installed from the APK on a real phone over mobile data, with `docs/screenshot_about_release.png` taken on that phone
- [x] 14. GitHub Release `v1.0.0` with the arm64 APK attached

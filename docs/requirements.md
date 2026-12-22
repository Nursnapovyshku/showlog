# Requirements matrix

Status on 2026-12-23. ✅ = done, with proof. ⏳ = still to do, and the reason.

## Final project (F1–F18)

| # | Status | Proof |
|---|---|---|
| F1 | ✅ | Three features, `catalogue`, `watchlist` and `account`. Each has models, repositories, a notifier, screens and tests, and an owner in TEAM.md. |
| F2 | ✅ | Seven screens: Login, Shows, Show details, Watchlist, Entry form, Settings, About. An empty watchlist offers "Browse shows". |
| F3 | ✅ | `AuthGate`, the token in `SecureStore`, and sign-out with a confirm. A 401 goes through `onUnauthorized` in `main.dart`. Covered by `auth_gate_test.dart`. |
| F4 | ✅ | Infinite scroll over `/shows?page=N` and a 500 ms debounced `/search/shows`. Covered by `catalogue_notifier_test.dart` (debounce, stale answers). |
| F5 | ✅ | `ShowWithEntry.join`, tested in `watch_entry_test.dart`. |
| F6 | ✅ | Two columns at ≥ 600 px on Shows and Watchlist, and a row layout on Show details (`LayoutBuilder`); there is a widget test at 900 px. Dark mode comes from the theme. Font at 200 % is shown in `docs/screenshots/largest_font_*.png`. |
| F7 | ✅ | `ConfirmDialog` for delete and sign-out. Save and Log in are disabled while they run. Every list has four states. Errors show under the fields. `PopScope` guards unsaved changes. |
| F8 | ✅ | TVmaze and MockAPI, with their URLs in TEAM.md. Only `http` is used. |
| F9 | ✅ | File cache with "Offline — saved N min ago", checked with airplane mode on the emulator (`docs/screenshots/offline_cache.png`). The watchlist shows "You are offline" with Retry, and keeps the old rows when it has them. |
| F10 | ✅ | `ApiErrorText.of` and `ErrorView` (exhaustive switch). 404 shows "Go back"; `BadResponseException` names the field and is `log()`ged. |
| F11 | ✅ | `USE_FAKES=true` covers every screen with deterministic fakes. |
| F12 | ✅ | 85 tests, offline, in about 6–13 s. |
| F13 | ✅ | analyze 0, format clean, `check_layers.sh` empty (README). |
| F14 | ✅ | `docs/decisions.md`: 15 decisions. |
| F15 | ⏳ | v1.0.0 has been released. v1.1.0 is still to come, with a version bump and a CHANGELOG entry. |
| F16 | ✅ | applicationId, icon, splash and name; signed (`docs/keystore.md`); obfuscated; symbols attached to the Release; checklist in the README. |
| F17 | ⏳ | About shows everything the brief asks for (checked on the emulator). **Not yet** installed on a real phone over mobile data; `docs/screenshot_about_release.png` will be taken on that phone. |
| F18 | ⏳ | The README is complete. **The two-minute recording has not been made yet.** |

## Lab 2 (R1–R45): only the points that need a note

| # | Status | Note |
|---|---|---|
| R1–R3 | ✅ | Individual project: one owner, and every PR gets a self-review comment before merge. |
| R4 | ⏳ | CHANGELOG has 1.0.0; the second entry comes with v1.1.0. |
| R33 | ✅ | `docs/packages.md`, and `pubspec.lock` is committed. |
| R37 | ✅ | Both outputs are in the README. |
| R38 | ✅ | `docs/trace.md`: a real crash, planted and reverted. |
| R40 | ✅ | `docs/keystore.md` with the `keytool -printcert` output. |
| R41 | ✅ | `env/prod.json`; About shows the version, the mode, `Env.name` and the hosts. There is no developer host switch. |
| R42 | ✅ | Icon, splash, name; INTERNET and CAMERA only, plus usage strings in `Info.plist`. |
| R43 | ⏳ | Built and archived; installing on a real phone is still to do (F17). |
| R44 | ⏳ | v1.0.0 is released; v1.0.1 or later is still to come. |
| — | ⏳ | Postman screenshots of both APIs (`docs/postman_*.png`) still have to be taken by hand. |

# Packages (R33)

The data below comes from the pub.dev API (`/api/packages/<name>`, `/score`, `/publisher`), fetched on 2026-12-23 for the exact versions locked in `pubspec.lock`, which is committed.
"Released" is the publish date of that version. "Deps" is the number of direct dependencies of that version.

| Package | Version | Publisher | Released | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|---|
| provider | 6.1.6 | dash-overflow.net | 2026-12-10 | all 6 | 160/160 | 3 | The course's state tool: `ChangeNotifierProvider` with `watch`, `read` and `select`; small and stable. |
| http | 1.7.0 | dart.dev | 2026-12-10 | all 6 | 160/160 | 4 | The only HTTP client allowed (F8); `MockClient` lets the API layer be tested offline. |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | 2026-09-16 | all 6 | 160/160 | 7 | Keychain and Keystore for the auth token, the only place the token lives (R29). |
| shared_preferences | 2.5.6 | flutter.dev | 2026-10-05 | all 6 | 150/160 | 7 | Small settings that are not secret (dark mode, default filter, photo path), read before `runApp`. |
| path_provider | 2.1.6 | flutter.dev | 2026-06-15 | 5 (no web) | 150/160 | 6 | The application documents directory for the catalogue cache and the photo, never the temp directory (R30, R32). |
| image_picker | 1.2.4 | flutter.dev | 2026-10-06 | all 6 | 150/160 | 8 | Takes the profile photo with the camera; we handle the `null` it returns on Cancel (R31). |
| permission_handler | **12.0.1** | baseflow.com | 2025-07-03 | android, ios, windows, web | 160/160 | 7 | Asks for the camera at the tap, handles every status and opens the app settings. It stays on 12.x because 13.x breaks the Gradle build (decision D14). |
| url_launcher | 6.3.3 | flutter.dev | 2026-10-02 | all 6 | 150/160 | 8 | "Open on TVmaze" and "Official site" on the detail screen; the returned `bool` is checked. |
| package_info_plus | 10.2.2 | fluttercommunity.dev | 2026-10-01 | all 6 | 150/160 | 10 | Version and build number on About (R41, F17). |
| flutter_lints (dev) | 6.0.0 | flutter.dev | 2025-05-27 | all 6 | 160/160 | 1 | The lint set; we add `avoid_print`, `unawaited_futures`, `prefer_const_constructors` and `prefer_single_quotes` (R37). |
| fake_async (dev) | 1.3.3 | dart.dev | 2025-01-28 | all 6 | 150/160 | 2 | Proves the 500 ms debounce in a test without waiting in real time. |
| flutter_launcher_icons (dev) | 0.14.4 | fluttercommunity.dev | 2025-06-10 | 5 (no web) | 140/160 | 7 | Generates the adaptive Android icon and the iOS icons from `assets/icon/` (R42). |
| flutter_native_splash (dev) | 2.4.7 | jonhanson.net | 2025-10-17 | android, ios, web | 160/160 | 11 | Generates the splash screen, including the Android 12 splash API (R42). |

"All 6" means android, ios, linux, macos, web and windows.

Not used on purpose: Dio, Riverpod, BLoC, GetX, Freezed, json_serializable, Firebase and GraphQL.
The brief forbids backend SDKs, and four small models need no code generation.

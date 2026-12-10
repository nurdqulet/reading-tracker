# Packages — one verdict each

Checked on pub.dev on 10.12.2026: publisher, latest release, platforms,
pub points, number of direct dependencies. `pubspec.lock` is committed, so
everyone builds with exactly these versions.

| Package | Publisher | Latest release | Platforms | Points | Deps | Verdict |
|---|---|---|---|---|---|---|
| http | dart.dev | 1.6.0 · 2025-11-10 | all 6 | 160/160 | 4 | Keep: the Dart team's client, and `MockClient` from `package:http/testing` makes every network test offline. |
| provider | dash-overflow.net | 6.1.5+1 · 2025-08-19 | all 6 | 150/160 | 3 | Keep: the course's state management, tiny and stable; `watch`/`read`/`select` are all we need. |
| shared_preferences | flutter.dev | 2.5.6 · 2026-10-05 | all 6 | 160/160 | 7 | Keep: official, for small non-secret settings (dark mode, default subject, photo path). |
| flutter_secure_storage | steenbakker.dev | 11.2.0 · 2026-09-16 | all 6 | 160/160 | 7 | Keep: Keystore/Keychain for the token — the one value that must not sit in plain prefs. |
| path_provider | flutter.dev | 2.1.6 · 2026-06-15 | 5 (no web) | 160/160 | 6 | Keep: official way to find Documents for the book cache and the photo. |
| image_picker | flutter.dev | 1.2.4 · 2026-10-06 | all 6 | 160/160 | 8 | Keep: official camera/gallery picker for the profile photo. |
| permission_handler | baseflow.com | 13.x · 2026-12-07 | android, ios, windows, web | 160/160 | 7 | Keep: the only well-kept package that reports `permanentlyDenied` and opens app settings. |
| url_launcher | flutter.dev | 6.3.3 · 2026-10-02 | all 6 | 160/160 | 8 | Keep: official; `launchUrl` returns a bool we check. |
| package_info_plus | fluttercommunity.dev | 10.2.2 · 2026-10-01 | all 6 | 150/160 | 10 | Keep: version and build number for the About screen, from the platform, never typed by hand. |
| flutter_launcher_icons (dev) | fluttercommunity.dev | 0.14.4 · 2025-06-10 | android, ios, … | 150/160 | 7 | Keep as dev-only: runs once to generate icons, ships nothing. |
| flutter_native_splash (dev) | jonhanson.net | 2.4.8 · 2026-05-29 | android, ios, web | 160/160 | 11 | Keep as dev-only: generates the splash, including Android 12. |
| flutter_lints (dev) | flutter.dev | (SDK-pinned) | — | — | — | Keep: the lint set behind `flutter analyze`. |

Removed: `cupertino_icons` — the template adds it, the app uses no
Cupertino icon.

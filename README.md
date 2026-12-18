# Reading Tracker — a Flutter REST client

Find books on Open Library, put them on your own shelf, track pages, rating
and a review — online, offline and after a restart.

| Catalogue | Offline (cache + banner) | My shelf | About (release) |
|---|---|---|---|
| <img src="docs/list.png" width="200"> | <img src="docs/offline.png" width="200"> | <img src="docs/shelf.png" width="200"> | <img src="docs/screenshot_about_release.png" width="200"> |

Screenshots: the signed release APK (`1.0.1`, `env/prod.json`) on a Pixel 7
emulator. Postman screenshots of both APIs (200 / 201 / 200 / 200 / 404) are
in [`docs/postman/`](docs/postman/), the releases page in
[`docs/screenshot_release_page.jpg`](docs/screenshot_release_page.jpg).

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true                 # no network needed (the defence build)
flutter run                                              # defaults: Open Library + example host
flutter run --dart-define-from-file=env/local.json       # local settings
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Release APK (arm64): see **Releases** → v1.1.1 — install on any Android phone.
Demo sign-in: `emilys` / `emilyspass` (dummyjson.com's public demo user).

## Architecture (five lines)

- `features/<name>/` — model, repository (interface + Http… + Fake…), ChangeNotifier, screens, per feature: `books`, `shelf`, `auth`, `stats`, `settings`, `welcome`, `about`, `home`
- `core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, status before body, sealed `ApiException` (6 cases), `JsonRead` that names the bad field
- repositories behind `abstract interface class`; fakes for tests and `USE_FAKES=true`; `main.dart` is the only file that names an Http… class
- storage: shared_preferences (settings), secure storage (token), a file in Documents (book cache with its timestamp, profile photo)
- `flutter test`: **63 tests** — models, JSON, error mapping, ChangeNotifier rules (debounce, paging, the join), validators, one widget test per feature and the welcome gate

## Screens

Welcome (first launch only) · Login · Find books (search as you type,
next page on scroll, subjects, list/grid at 600 px, four states, offline
banner, my shelf status on each book) · Book detail (nested data, links, *Add to my shelf*) ·
My shelf (four states, swipe to delete with a question) · Entry form (create
and edit, validators, date pickers, dropdowns, PopScope) · Settings (dark
mode, default subject, photo, sign out) · About (version, mode, env, hosts,
licences) · Stats (books read, pages, average rating, this year; two
columns at 600 px).

## Team

| Area | Owner | Reviewer |
|---|---|---|
| core/api, core/storage, core/widgets | Nurdaulet | Nurdaulet |
| books (catalogue) | Nurdaulet | Nurdaulet |
| shelf (collection) | Nurdaulet | Nurdaulet |
| auth, settings, about, home | Nurdaulet | Nurdaulet |
| tests, release | Nurdaulet | Nurdaulet |

Done individually (allowed for Lab 2); see [TEAM.md](TEAM.md).

## Quality

```
$ flutter analyze
No issues found!
$ dart format .
Formatted 91 files (0 changed)
$ flutter test
All tests passed!   (63)
$ bash tool/check_layers.sh
                    (prints nothing)
```

## Decisions

Fifteen one-line decisions, each with the alternative that was rejected:
[docs/decisions.md](docs/decisions.md).

## Pre-release checklist (fourteen boxes)

- [x] applicationId is ours: `kz.nurdaulet.reading_tracker` — `android/app/build.gradle.kts`
- [x] versionCode / versionName come from `flutter.*`; pubspec bumped to `1.1.1+4` — `pubspec.yaml`
- [x] Release signed with our own upload key — `docs/printcert.txt` (CN=Nurdaulet Zhaksylyk, O=KBTU)
- [x] `*.jks`, `*.keystore`, `android/key.properties` gitignored, never in history — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → empty
- [ ] Keystore backed up outside this laptop — NOTES (where, not the password)
- [x] INTERNET in the main manifest — `android/app/src/main/AndroidManifest.xml`
- [x] Only the permissions we use (INTERNET, CAMERA) with iOS usage strings — `Info.plist`
- [x] Host from `--dart-define-from-file=env/prod.json`, `fromEnvironment` only in `lib/core/env.dart` — `tool/check_layers.sh`
- [x] Developer host switch only behind `kDebugMode` — `settings_screen.dart`
- [x] Our icon (adaptive) — `assets/icon/`, `mipmap-anydpi-v26`
- [x] Our splash, Android 12 included — `values-v31/styles.xml`
- [x] Our app name "Reading Tracker" — manifest `android:label`, `CFBundleDisplayName`
- [x] Built with `--obfuscate --split-debug-info`, symbols archived per version — `releases/1.0.0+1/`, `releases/1.0.1+2/`, `releases/1.1.0+3/`, `releases/1.1.1+4/` (outside git)
- [ ] Installed from the APK file on a real phone over mobile data — so far on the emulator: `docs/screenshot_about_release.png` shows `1.0.1 · release · prod`

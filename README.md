# Raff — رفّ | كتب مجانية

Raff (رفّ, "shelf") is a Flutter free-ebooks browser built on the [Google Books API](https://developers.google.com/books/docs/v1/using) (requires a Google Books API key via `--dart-define`). Application ID: `com.hsmsoftware.raff`. Version `2.2.0+4`.

## Current Features

"Night Shelf" (رفّ الليل): books standing on wooden shelves, dark navy
`#100B20` + coral `#EF8262`, Arabic-first with a one-tap English toggle
(RTL/LTR follows the locale). Bottom navigation: الرئيسية / بحث / رفّي
(Home / Search / My Shelf). No fake ratings or prices — every label shown
comes from the real API response or is omitted.

- **Splash**: Night Shelf identity (logo mark, Raff — رفّ, bilingual tagline), then home.
- **Home**: Greeting header, search entry, and category chips (programming, fiction, science, history, biography, business, cooking, travel). A category is fetched only when its chip is tapped and is cached in memory for the session (shared daily API quota). Featured books stand on a wooden shelf (one leaning); newest arrivals list below. Pull-to-refresh refetches the current category only. Loading shimmer, honest error state with retry (including the HTTP 429 quota message), and empty states.
- **Search**: Real debounced (600 ms, min 2 characters) Google Books search with recent searches persisted locally (max 8, clearable) and an honest empty state.
- **Book Details**: Cached cover with shimmer + shelf-motif fallback, real metadata chips only when present (pages, publisher, published date, language, categories), expandable description, preview button only when `previewLink` exists (`url_launcher`), heart toggle, reading-status selector, and similar books queried by the book's real first category (excluding itself).
- **رفّي (My Shelf)**: Favorites persisted locally with `shared_preferences` (minimal book JSON, renders offline), status per book (على رفّي / بقراه دلوقتي / خلّصته), real counters, status filter, and removal.

Not yet verified live: per-category result counts still need a run with the
owner's API key. Alexandria/Amiri font files are deferred binary assets —
the platform default family is used until they are added.

## Tech Stack

- **Framework**: Flutter & Dart (`>=3.13.5 <4.0.0`)
- **State Management**: `flutter_bloc` (`Cubit`)
- **Navigation**: `go_router`
- **Networking & Error Handling**: `dio`, `dartz`, `equatable`
- **Dependency Injection**: `get_it`
- **Local Storage**: `shared_preferences`
- **UI & Utilities**: `cached_network_image`, `flutter_svg`, `shimmer`, `url_launcher`, `flutter_localizations` (SDK)
- **Infra (guarded, dart-define only)**: `firebase_core`, `firebase_remote_config`, `sentry_flutter`

## Getting Started

### Prerequisites

- Flutter SDK (`3.47.7` / Dart `3.13.5` or compatible)
- An iOS simulator, Android emulator, or physical device
- A Google Books API key

### Run Locally

```bash
git clone https://github.com/HusseinMohamed99/Bookly.git
cd Bookly
flutter pub get
flutter run --dart-define=GOOGLE_BOOKS_API_KEY=<your_api_key>
```

The API key is only ever passed via `--dart-define`; never commit it to the
repository. Without a key the app still launches, but the home feed shows an
error state instead of books.

### App Icons

Launcher icons for Android, iOS, macOS and web are generated from the
bookshelf mark by a dependency-free Python script (standard library only):

```bash
python3 tool/generate_icons.py            # writes into the platform folders
python3 tool/generate_icons.py --out-root /tmp/raff-icons   # preview elsewhere
```

Android also ships an adaptive icon (vector foreground on a navy
background) under `android/app/src/main/res/`, so API 26+ devices do not
depend on the generated PNGs.

### Verification Commands

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Infrastructure (Firebase / Sentry / Fastlane / CI)

Everything in this section is **guarded**: with no configuration the app
runs fully offline-first — Firebase/Remote Config and Sentry stay disabled
and nothing blocks the user. Configuration is passed **only** via
`--dart-define`; no secret, `google-services.json`, or
`GoogleService-Info.plist` is ever committed.

### Dart-defines (names only)

| Define | Purpose |
| --- | --- |
| `GOOGLE_BOOKS_API_KEY` | Google Books API key (feed/search) |
| `SENTRY_DSN` | Enables Sentry crash reporting (no PII, low sample rate) |
| `APP_ENV` | Sentry environment (default `production`) |
| `FIREBASE_API_KEY` | Firebase options (with the three below) |
| `FIREBASE_APP_ID` | Firebase app id — **pending**: register the Android/iOS apps for `com.hsmsoftware.raff` in the Firebase project first |
| `FIREBASE_MESSAGING_SENDER_ID` | Firebase sender id |
| `FIREBASE_PROJECT_ID` | Firebase project id (default `raff-cc603`; not a secret) |
| `FIREBASE_STORAGE_BUCKET` | Optional; only needed for Firebase Storage |

Remote Config parameters (all optional, safe in-app defaults):
`latest_version`, `min_supported_version`, `force_update_enabled`,
`maintenance_mode`, `maintenance_message_ar`, `maintenance_message_en`.
Maintenance mode shows a bilingual blocking screen; a forced update
blocks only when `force_update_enabled` is true **and** the running
version is below `min_supported_version`.

### Fastlane

```bash
cd android && bundle install && bundle exec fastlane build   # release APK
cd android && bundle exec fastlane beta    # + Firebase App Distribution
cd android && bundle exec fastlane release # APK + App Bundle, no upload
cd ios && bundle install && bundle exec fastlane build       # unsigned iOS
```

Lanes read the defines above from the environment. `beta` skips cleanly
unless `FIREBASE_APP_ID` + `FIREBASE_TOKEN` are set; iOS `beta`/`release`
are placeholders until an Apple Developer account exists. The Android
release build is **debug-signed** until the owner adds a real signing
config — do not publish it to Google Play as-is.

### CI / Release workflows

Canonical copies live in `tool/ci-workflows/` (`ci.yml`, `release.yml`)
so they are part of repo history; the live copies belong in
`.github/workflows/`. The GitHub connector cannot write workflow files,
so **the owner uploads/updates `.github/workflows/*.yml` via the GitHub
web UI** (copy the contents from `tool/ci-workflows/`).

- `ci.yml` — Linux, concurrency-cancelled, docs-only changes ignored:
  format/analyze/test, then a debug APK build (icons generated, no
  dart-defines) uploaded as an artifact.
- `release.yml` — on `v*` tags or manual dispatch: release APK built
  with dart-defines from repository secrets (same names as above;
  absent secrets are omitted), uploaded as an artifact and published
  to a GitHub Release via the `gh` CLI.

### Pending owner setup

1. Register the Android (and later iOS) app `com.hsmsoftware.raff` in
   Firebase, then supply `FIREBASE_API_KEY` / `FIREBASE_APP_ID` /
   `FIREBASE_MESSAGING_SENDER_ID` as defines/secrets.
2. Create the Sentry project and supply `SENTRY_DSN`.
3. Upload the workflow files to `.github/workflows/` via the web UI and
   add the repository secrets.
4. Add a real Android signing config before any store submission.

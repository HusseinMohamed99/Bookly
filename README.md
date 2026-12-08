# Raff — رفّ | كتب مجانية

Raff (رفّ, "shelf") is a Flutter free-ebooks browser built on the [Google Books API](https://developers.google.com/books/docs/v1/using) (requires a Google Books API key via `--dart-define`). Application ID: `com.hsmsoftware.raff`. Version `2.1.0+3`.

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

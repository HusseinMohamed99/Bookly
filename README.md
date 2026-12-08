# Raff — رفّ | كتب مجانية

Raff (رفّ, "shelf") is a Flutter free-ebooks browser built on the [Google Books API](https://developers.google.com/books/docs/v1/using) (requires a Google Books API key via `--dart-define`). Application ID: `com.hsmsoftware.raff`.

## Current Features

- **Splash Screen**: Animated launch screen with the Raff bookshelf mark that transitions to the home feed.
- **Home Feed**: Loads featured and newest free programming e-books from the Google Books API with loading indicators and error states.
- **Book Details**: Displays cover artwork, title, primary author, an external preview launcher (`url_launcher`), and a similar-books carousel.
- **Search Screen (Stub)**: The search route currently renders a UI placeholder only; live API search queries are not yet implemented.

## Tech Stack

- **Framework**: Flutter & Dart (`>=3.13.5 <4.0.0`)
- **State Management**: `flutter_bloc` (`Cubit`)
- **Navigation**: `go_router`
- **Networking & Error Handling**: `dio`, `dartz`, `equatable`
- **Dependency Injection**: `get_it`
- **UI & Utilities**: `cached_network_image`, `flutter_svg`, `shimmer`, `url_launcher`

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

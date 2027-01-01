# Popular Movies · Prandana

Discover movies and TV shows, save favorites, and manage a TMDB watchlist in English or Arabic.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart SDK ^3.10.1](https://img.shields.io/badge/Dart-%5E3.10.1-0175C2?logo=dart&logoColor=white)
![TMDB API](https://img.shields.io/badge/TMDB-API-032541?logo=themoviedatabase)
![Android and iOS](https://img.shields.io/badge/Android_%7C_iOS-333333)

## App preview

### Demo · 32 seconds

![App demo](assets/screenshots/demo.gif)

### Screenshots

| Home · Light | Movie details · Dark | TV show details · Light | See all TV shows · Dark |
| :---: | :---: | :---: | :---: |
| ![Home](assets/screenshots/home-light.jpg) | ![Movie details](assets/screenshots/_movie-details-dark.jpg) | ![TV show details](assets/screenshots/tv-show-details-light.jpg) | ![All TV shows](assets/screenshots/_all-tv-shows-dark.jpg) |

| Search · Arabic RTL | Favorites · Light | Watchlist · Dark | Account & settings · Arabic RTL |
| :---: | :---: | :---: | :---: |
| ![Arabic search](assets/screenshots/_search-ar.jpg) | ![Favorites](assets/screenshots/favorites-light.jpg) | ![Watchlist](assets/screenshots/_watchlist-dark.jpg) | ![Arabic account bottom sheet](assets/screenshots/_account-sheet-ar.jpg) |

## Key features

- Browse popular movies and TV shows by category. Open a title for its overview, genres, ratings, and TV seasons where applicable.
- Search by title and narrow results by media type and year.
- Save favorites locally as a guest. After signing in with TMDB, choose whether to merge or discard guest favorites.
- Sync favorites and manage a personal watchlist with a TMDB account. Undo a removal from Favorites.
- Switch between light and dark themes and between English and Arabic with right-to-left layouts.

## Architecture & tech stack

The project organizes code by feature and follows Clean Architecture conventions. In features such as movie details, the layers divide responsibilities as follows.

- **Data** implements repositories, fetches TMDB responses, and maps models to domain entities.
- **Domain** defines entities and repository contracts.
- **Presentation** uses BLoCs and Cubits to turn user actions and repository results into screen state.

### Project structure

```text
lib/
├── main.dart    App entry point
├── app/         App configuration, theme and locale state
├── core/        Shared UI, networking, routing, storage and dependency injection
├── features/    Auth, home, search, movie and TV details, TV listings, favorites and watchlist
└── l10n/        English and Arabic resources
test/            Unit and widget tests
```

| Area | Packages |
| --- | --- |
| State and equality | `flutter_bloc`, `equatable` |
| Dependency injection | `get_it`, `injectable` |
| Navigation and links | `go_router`, `app_links`, `url_launcher`, `share_plus` |
| Networking | `dio`, `internet_connection_checker_plus` |
| Storage | `flutter_secure_storage`, `shared_preferences`, `hive`, `hive_flutter` |
| Localization and text | `flutter_localizations`, `intl`, `characters` |
| Images and motion | `cached_network_image`, `flutter_svg`, `flutter_animate` |
| Code generation | `build_runner`, `injectable_generator`, `json_annotation`, `json_serializable` |
| Testing and linting | `flutter_test`, `bloc_test`, `mocktail`, `flutter_lints` |

## Engineering highlights

- **Optimistic updates.** The watchlist updates immediately, ignores repeated taps while a request is pending, and rolls back only the affected item on failure.
- **Pagination and race handling.** Home merges pages by ID to avoid duplicates. TV listings ignore late responses after a category change.
- **Shared UI.** Movie and TV screens reuse the details layout, poster widgets, and metadata formatters in [lib/core](lib/core/).
- **Session handling.** The app stores pending sign-in tokens and TMDB session IDs in secure storage and checks callback tokens against the pending request.

## Getting started

Install Flutter with a Dart SDK compatible with `^3.10.1` and start an Android emulator or iOS simulator, or connect a device.

### 1. Clone and install dependencies

```sh
git clone https://github.com/Amlsakr/PopularMovies.git
cd PopularMovies
flutter pub get
```

### 2. Configure TMDB

Copy [secrets.example.json](secrets.example.json) to `secrets.json` in the project root. Replace the placeholder with your **API Read Access Token** from [TMDB API settings](https://www.themoviedb.org/settings/api).

```json
{
  "TMDB_ACCESS_TOKEN": "YOUR_TMDB_READ_ACCESS_TOKEN"
}
```

Enter the raw token without the `Bearer` prefix. The app adds it to requests. Git ignores `secrets.json`. Keep the token out of commits and screenshots. Build-time values can be extracted from distributed apps.

### 3. Run the app

```sh
flutter run --dart-define-from-file=secrets.json
```

The app reads `TMDB_ACCESS_TOKEN` through `String.fromEnvironment`. Restart with the same command after changing the file. Use guest mode to explore or sign in through TMDB to access the watchlist.

## Testing & quality

Run both commands from the repository root.

```sh
flutter analyze
flutter test
```

Tests cover repository behavior, authentication callbacks, pagination, stale responses, and failed optimistic updates. Widget tests also exercise Arabic RTL layouts, dark mode, and guest access to the watchlist.

## Author & links

**Aml Sakr** · [LinkedIn](https://www.linkedin.com/in/amlmohamedsakr) · [GitHub repository](https://github.com/Amlsakr/PopularMovies)

This product uses the TMDB API but is not endorsed or certified by TMDB.

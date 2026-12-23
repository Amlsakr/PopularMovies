---
name: build-tmdb-feature
description: >-
  End-to-end Clean Architecture workflow for building a new TMDB feature in the
  popular_movies Flutter app (e.g., Movie Details, TV Show Details, Favorites,
  Search). Use when creating or refactoring a feature's models, data sources,
  repository, BLoC, UI widgets, dark-mode styling, DI codegen, and unit tests.
---

# Build a TMDB Feature (`popular_movies`)

Follow this workflow whenever implementing a new feature (such as Movie/TV Details, Favorites, or Search) so it matches the architecture, network/error handling, BLoC patterns, dark-mode rules, and test coverage established in `lib/features/home`.

## 1. Feature Structure (Clean Architecture)

Create files under `lib/features/<feature>/`:

```text
lib/features/<feature>/
├── domain/
│   ├── entities/          # Immutable Equatable entities (no JSON/Dio imports)
│   └── repositories/      # abstract interface class <Feature>Repository
├── data/
│   ├── models/            # @JsonSerializable() + Equatable + part '<name>.g.dart'
│   ├── mappers/           # Model -> Entity extensions + TMDB image URL resolution
│   ├── datasource/        # Remote (Dio) + optional Local (SharedPreferences)
│   └── repositories/      # <Feature>RepositoryImpl with NetworkInfo + Result<T>
└── presentation/
    ├── bloc/              # <Feature>Bloc (@injectable), <Feature>Event, <Feature>State
    ├── <feature>_screen.dart
    └── widgets/           # Theme-aware, section-scoped widgets
```

## 2. Core Networking, Constants & Error Handling

Always reuse the existing core infrastructure instead of creating ad-hoc HTTP or error logic:

- **API endpoints & query keys**: Add paths/keys to `lib/core/network/api_constants.dart` (use `ApiConstants.imageBaseUrl` for poster/backdrop URLs).
- **Local storage keys**: Add `SharedPreferences` keys to `lib/core/utils/constants/app_constants.dart`.
- **UI strings**: Add all user-facing labels, empty states, and retry/error fallbacks to `lib/core/theme/string/app_string.dart` (never hardcode strings in widgets).
- **Auth & interceptors**: Inject `Dio` from `NetworkModule` (`AuthInterceptor` reads `TMDB_ACCESS_TOKEN` from `--dart-define-from-file=secrets.json`, `ErrorMappingInterceptor` maps errors, `PrettyDioLogger` logs requests).
- **Repository guard pattern**: Wrap remote calls in a `_guard` helper that:
  1. Checks `await _networkInfo.isConnected` and returns `const Result.error(NetworkFailure())` when offline.
  2. Catches `DioException` using `e.error is Failure ? e.error! as Failure : e.toFailure()`.
  3. Catches `Failure` and fallback `Object` (`UnknownFailure`).

## 3. Data Layer (Models, Data Sources & Repository)

- **Models**: Make every model an immutable `Equatable` class with `@JsonSerializable()`, explicit `@JsonKey(name: '...')` for snake_case TMDB fields, and safe defaults for nullable TMDB fields.
- **Pagination**: Reuse `PaginatedResponseModel<T>` and `PaginatedResult<T>`. Clamp incoming pages (`page < 1 ? 1 : page`).
- **Local caching**: In `<Feature>LocalDataSource` (`@LazySingleton(as: ...)`), wrap `SharedPreferences` decoding in `try/catch` so corrupted data returns an empty fallback instead of crashing.
- **DI annotations**:
  - Data sources & repository implementation: `@LazySingleton(as: <Interface>)`
  - BLoC: `@injectable`

## 4. Presentation Layer (BLoC & Router)

- **Router wiring**: Register the route in `lib/core/router/app_routes.dart` and `lib/core/router/app_router.dart`, providing the BLoC via `BlocProvider(create: (_) => getIt<<Feature>Bloc>()..add(const <Feature>Started(...)))`.
- **Race-condition protection**: For any switchable filter/category/tab or detail reload, maintain a monotonic `int _requestToken = 0` incremented on each load and verify `requestToken == _requestToken` before emitting after `await` (also guard pagination requests against stale category/filter switches).
- **Pagination deduplication**: When appending page 2+, filter out items whose `id` already exists in `state`.
- **Pagination error feedback**: Store `paginationErrorMessage` and an incrementing `paginationErrorNonce` in state so a `BlocListener` shows a `SnackBar` even if the same error occurs twice in a row.
- **Scoped rebuilds**: Use multiple `BlocBuilder`s with `buildWhen` (or `BlocSelector`) per screen section so unrelated sections do not rebuild on state changes.
- **Local persistence**: For actions like favorites/bookmarks, emit the updated state immediately (optimistic UI) and persist via the repository.

## 5. UI, Animations & Dark Mode Rules

Before writing or reviewing widgets, read the project UI & dark mode checklist:
[UI & Dark Mode Checklist](./references/ui-and-dark-mode-checklist.md)

Key rules to always check:
- Never put `Entrance` inside `ListView.builder` / `ListView.separated` `itemBuilder` (items will disappear on scroll).
- Use card-shaped shimmering skeletons (`flutter_animate` `.shimmer()`) during initial load and `isLoadingMore`.
- Never use `colors.mirageApprox` for dark card backgrounds or poster scrims (it flips to near-white `#F5F6F7` in dark mode). Use `colors.scrimOverlay`, `colors.badgeScrim`, or `colors.surfaceContainer`.
- Always tint `SvgPicture.asset` icons with `ColorFilter.mode(..., BlendMode.srcIn)` so they adapt to dark mode.

## 6. Code Generation, Tests & Verification

Run these steps in order after implementing the feature:

1. **Generate `.g.dart` models and `get_it`/`injectable` DI config**:
   ```powershell
   dart run build_runner build
   ```
   *(Do not pass `--delete-conflicting-outputs`; `build_runner` 2.15+ removed that flag.)*

2. **Write unit tests** under `test/features/<feature>/`:
   - `data/repositories/<feature>_repository_impl_test.dart`: local cache hit, remote fetch + cache write, offline `NetworkFailure`, page clamping, and `DioException` -> `Failure` mapping.
   - `presentation/bloc/<feature>_bloc_test.dart` (`bloc_test` + `mocktail`): initial load, error state, pagination deduplication, pagination error feedback, stale-response race condition, and persisted user actions.

3. **Run static analysis** (must report 0 errors/warnings):
   ```powershell
   dart analyze lib/features/<feature> test/features/<feature>
   ```

4. **Run unit tests** (all tests must pass):
   ```powershell
   flutter test test/features/<feature>
   ```

5. **Run on device/emulator with TMDB token**:
   ```powershell
   flutter run --dart-define-from-file=secrets.json
   ```
   *(A full restart is required whenever assets, native splash, or `--dart-define` values change.)*

---
name: reuse-and-quality
description: >-
  Enforce code reuse over duplication and maintain UI, logic, theme, and test
  quality across the popular_movies Flutter app. Trigger whenever building a new
  feature, creating or editing screens/widgets, refactoring shared code, or
  reviewing existing code for duplication and consistency.
---

# Reuse & Quality (`popular_movies`)

Follow this skill strictly when building features/screens or reviewing code so every addition maximizes reuse from `lib/core/` with zero regressions.

## Core Architecture Context

- **Features** (`lib/features/<feature>/`) follow Clean Architecture: `data` → `domain` → `presentation` with `Bloc`/`Cubit` and `go_router`.
- **Shared code** lives in `lib/core/`:
  - `lib/core/widgets/` — cross-feature UI primitives (`AppSurfaceCard`, `AppInnerCard`, `AppAnnotatedRegion`, `AppContentConstraint`, `AppErrorView`, `AppStatusView`, `AppPillButton`, `AppSearchField`, `AppSegmentedControl`, `AppSettingsSection`, `AppAvatar`, `AppShimmer`, `ShimmerBox`, `AuthButton`, `Entrance`, `PressScale`, `GlassCircleButton`, `FavoriteToggleBadge`, `GenreFilterChip`, `HorizontalMediaList`, `HorizontalMediaStateView`, `MediaCardPlaceholder`, `MediaPosterImage`, `MediaPosterTile`, `MediaRatingBadge`, `MediaRatingLabel`) and `lib/core/widgets/details/` for details-only shells (`MediaDetailsView`, `MediaDetailsScaffold`, `MediaDetailsHeroHeader`, `MediaDetailsStatsCard`, `MediaDetailsAttributionCard`, `MediaDetailsActionsBar`, `MediaDetailsShimmer`, `StaggeredSections`).
  - `lib/core/utils/` — `constants/` (`AppConstants`, `AppAssets`), `extensions/` (`SnackBarContextExtension.showSnack`), `formatters/` (`AirDateFormatter`, `CompactNumberFormatter`, `ParsedIsoDate`/`extractIsoYear`, `LocalizedMetadata`, `MediaMetadataFormatter`, `RuntimeFormatter`, `sanitizers`, `string_helpers`), `pagination_helpers.dart` (`normalizePage`, `mergeUniqueById`, `toggleIdInSet`, `sequentialEventTransformer`), and `web_url_helper.dart`.
  - `lib/core/theme/` — `context.colors` (`AppColorsExtension`, `LightAppColor`, `DarkAppColor`), `context.typography` (`AppTypographyExtension`), `context.dimens` (`Dimens`), and `AppString`/`localizeMessage`.
  - `lib/core/data/`, `lib/core/storage/`, `lib/core/network/`, `lib/core/presentation/details/` — `CachedMediaDetailsLoader`, `LruTtlCache`, `JsonTimestampCache`, `AppPreferences`, `guardRemoteCall`, `requireResponseData`, `resolveTmdbImageUrl`, `media_model_mapper_helpers`, `MediaDetailsLoaderMixin` (`handleOptimisticIdToggle`).

## Workflow: Building a Feature or Screen

### Step 1 — Scan First
Before writing any new widget, helper, or constant:
- Search `lib/core/widgets/` and `lib/core/utils/` for an existing widget, formatter, mapper, or constant that already fits (or fits with a small optional parameter).
- Search existing features (`home`, `search`, `movie_details`, `tv_show_details`, `auth`) for similar cards, chips, headers, dialogs, shimmers, pagination, or cache logic.

### Step 2 — Reuse or Extract
- **Reuse directly** when a `lib/core/` component already exists (e.g., `AppSurfaceCard` instead of hand-rolling card `BoxDecoration`, `AppAnnotatedRegion` instead of `AnnotatedRegion<SystemUiOverlayStyle>`, `AppPillButton` instead of custom pill chips, `MediaPosterTile` + `MediaPosterTile.cardShadow` instead of custom poster containers, `context.showSnack` instead of raw `ScaffoldMessenger`, `AppAssets` instead of inline asset strings).
- **Extend conservatively** when an existing `lib/core/` widget is a near-match (e.g., adding optional `trailingIcon`, `iconSize`, `enableShimmer`, or color overrides with defaults preserving existing call sites).
- **Extract to `lib/core/`** when a needed widget or helper currently lives inside another feature (e.g., `home` or `details`): move it to `lib/core/`, keep a backwards-compatible `export`/`typedef` if existing tests import the old path, and wire both features to it.

### Step 3 — Plan Before Editing
Before modifying files, present a concise plan listing:
- **Reused**: existing `lib/core/` widgets, helpers, and theme/constant tokens to use.
- **Extracted / Extended**: items being promoted to or extended in `lib/core/` (with parameters).
- **New files**: genuinely feature-specific files to create.

### Step 4 — Quality & Consistency Checklist
Verify every new or edited screen/widget against these rules:
- **Light & Dark mode**: Use `context.colors`, `Theme.of(context).colorScheme`, and `LightAppColor`/`DarkAppColor` (never hardcode hex colors in screens or `app_theme.dart`). Avoid `colors.mirageApprox` for dark scrims/backgrounds.
- **Localization & RTL**: Put all user-facing copy in ARB files (`AppLocalizations`), use `localizeMessage` for failure keys, use directional widgets/padding (`EdgeInsetsDirectional`, `PositionedDirectional`), and isolate LTR numbers/ratings where needed (`TextDirection.ltr`, `FontFeature.tabularFigures()`).
- **Responsive & Theme tokens**: Use `context.dimens`, `context.typography`, `AppConstants` (opacities, durations, elevations, `tabletBreakpoint`), and `AppAssets`. Scale fallback icons proportionally to widget `size` (never hardcode a large fixed icon size inside a variable-sized widget like `AppAvatar`).
- **Performance**: Use `const` constructors wherever possible; scope BLoC rebuilds with `buildWhen` or `BlocSelector`; never place `Entrance` inside lazy `ListView.builder` items.
- **Logic reuse**: Use `mergeUniqueById`, `toggleIdInSet`, `sequentialEventTransformer`, `CachedMediaDetailsLoader`, `handleOptimisticIdToggle`, `JsonTimestampCache`, `AppPreferences`, and `LocalizedMetadata` instead of duplicating boilerplate.
- **Verification**: Always verify with `dart-mcp-server` (`add_roots` → `analyze_files` → `run_tests`) for zero analyzer issues and 100% passing tests.

## Workflow: Reviewing Code

1. **Do not modify any files until the user approves the report/plan.**
2. Scan all target files for:
   - Exact copies and near-duplicate UI widgets (cards, posters, shimmers/placeholders, error/empty states, rating badges, chips/pills, headers, buttons, circular glass badges, status bar wrappers).
   - Repeated logic/helpers (caching, pagination deduplication, optimistic toggles, mappers, date/runtime/language formatters, error handling).
   - Hardcoded colors, text styles, border radii, magic opacities/breakpoints/elevations, asset paths, or user-facing strings.
3. Group findings by **Critical**, **Moderate**, and **Minor**. For every finding, list:
   - **Where it exists**: exact file paths & widget/method names.
   - **Suggested extraction**: shared name & target path under `lib/core/`.
   - **Parameters needed**: what varies between call sites.
4. End with a scan-coverage checklist confirming every inspected folder/file.

## Guardrails

- **Rule of 2+**: Only extract to `lib/core/` when code is genuinely shared across **2 or more places**. Never over-abstract simple one-off feature widgets.
- **Zero regressions**: Never break existing screens, visual styling, DI wiring, or widget tests when refactoring shared components. Preserve existing `ValueKey`s, default parameter values, and `Semantics` labels/toggled states.
- **Avoid unnecessary DI churn**: Prefer static/helper methods or preserving existing constructor signatures when refactoring data sources unless a DI change is explicitly needed (and re-run `build_runner` if DI annotations change).

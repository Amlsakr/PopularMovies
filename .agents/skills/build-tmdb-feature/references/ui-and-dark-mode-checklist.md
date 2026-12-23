# UI, Animation & Dark Mode Checklist (`popular_movies`)

Use this checklist when building or reviewing screens and widgets in `popular_movies`.

## Design Tokens
- Use `context.dimens` (`Dimens` tokens) for all spacing, radii, and sizes.
- Use `context.colors` (`AppColorsExtension`) and `Theme.of(context).colorScheme` for all colors.
- Use `context.typography` (`AppTypographyExtension`) for all text styles.
- Use `AppString` (`lib/core/theme/string/app_string.dart`) for all visible text.
- Respect `MediaQuery.disableAnimationsOf(context)` for entrance, shimmer, and transition animations.

## Horizontal Lists & Scrolling
- **Never wrap individual `ListView.builder` / `ListView.separated` items in `Entrance`**:
  `ListView` lazily creates and recycles items on scroll, which restarts `Entrance` at `opacity: 0` and makes cards vanish while scrolling. Wrap the outer list container in a single `Entrance` instead.
- **Loading placeholders**:
  - Show a horizontal row of card-shaped shimmering skeletons (`flutter_animate` `.animate(onPlay: (c) => c.repeat()).shimmer(...)`) during `initial` / `loading`.
  - Render the same card-shaped placeholder as the trailing item during `isLoadingMore`.
- **Elevated shadows in horizontal lists**:
  Set `clipBehavior: Clip.none` on horizontal `ListView`s so soft drop shadows (`blurRadius: dimens.dim26`, `spreadRadius: -dimens.dim8`, `offset: Offset(0, dimens.dim16)`) are not clipped.
- **Scroll reset**:
  Pass a `ScrollController` to horizontal lists and reset via `jumpTo(0)` in a `BlocListener` when the active category or filter changes.

## Posters, Badges & Text Readability
- Always place a dark bottom `LinearGradient` scrim (`[Colors.transparent, colors.scrimOverlay]`, `stops: const [0.55, 1.0]`) behind white text overlaid on posters or backdrops.
- For blurred glass badges (`BackdropFilter`), use `colors.badgeScrim` (translucent dark) rather than opaque gray tokens so the blur remains visible and contrast stays high in both themes.
- Always provide `placeholder` and `errorWidget` on `CachedNetworkImage`.

## Dark Mode Rules (Critical)
- **`colors.mirageApprox` flips to near-white (`#F5F6F7`) in dark mode**:
  - Use `colors.mirageApprox` for primary text and foreground icons.
  - **Never** use `colors.mirageApprox` for dark card backgrounds, image scrims, or fallback poster gradients — use `colors.scrimOverlay`, `colors.badgeScrim`, or `colors.surfaceContainer` instead.
- **SVG icon tinting**:
  `IconTheme` does **not** tint `SvgPicture.asset`. Always pass an explicit `colorFilter: ColorFilter.mode(..., BlendMode.srcIn)` using theme tokens (`colors.governorBayApprox`, `colors.outline`, `colors.mirageApprox`, etc.).
- **High-contrast text on accent backgrounds**:
  In dark mode, `colors.governorBayApprox` is bright periwinkle (`#7B8BFF`). Use `colorScheme.onSecondary` (`#121626` in dark mode, `#FFFFFF` in light mode) for text/icons placed on `governorBayApprox` backgrounds so contrast meets WCAG AA.
- **Cool-navy surface cohesion**:
  Dark surfaces follow `#121626` (`background`) -> `#1C2238` (`surface`) -> `#202740` (`surfaceContainer`) -> `#252B42` (`porcelainApprox`) -> `#2E3652` (`mysticApprox`).
- **Dark-mode image assets**:
  When a raster logo or illustration contains dark navy ink, provide a `_dark` asset variant and switch on `Theme.of(context).brightness == Brightness.dark`.

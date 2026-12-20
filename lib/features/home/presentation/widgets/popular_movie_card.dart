import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

import '../../domain/entities/movie.dart';

class PopularMovieCard extends StatefulWidget {
  const PopularMovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.useAccentShadow = false,
  });

  final Movie movie;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool useAccentShadow;

  @override
  State<PopularMovieCard> createState() => _PopularMovieCardState();
}

class _PopularMovieCardState extends State<PopularMovieCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final shadowColor = widget.useAccentShadow
        ? colors.crimsonApprox.withValues(alpha: 0.35)
        : colors.cardShadow;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: dimens.dim150,
            height: dimens.dim200,
            decoration: BoxDecoration(
              color: colors.scrimOverlay,
              borderRadius: BorderRadius.circular(dimens.dim22),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: dimens.dim26,
                  spreadRadius: -dimens.dim8,
                  offset: Offset(0, dimens.dim16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(dimens.dim22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _MoviePosterImage(
                    posterUrl: widget.movie.posterUrl,
                    useAccentShadow: widget.useAccentShadow,
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.55, 1.0],
                            colors: [
                              Colors.transparent,
                              colors.scrimOverlay,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: dimens.dim8,
                    left: dimens.dim8,
                    right: dimens.dim8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _RatingBadge(rating: widget.movie.voteAverage),
                        _FavoriteBadge(
                          isFavorite: widget.isFavorite,
                          onTap: widget.onFavoriteTap,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: dimens.dim8,
                    right: dimens.dim8,
                    bottom: dimens.dim8,
                    child: Text(
                      widget.movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.smallSemiBold.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoviePosterImage extends StatelessWidget {
  const _MoviePosterImage({
    required this.posterUrl,
    required this.useAccentShadow,
  });

  final String? posterUrl;
  final bool useAccentShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    Widget buildFallback() => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: useAccentShadow
              ? [colors.shirazApprox, colors.scrimOverlay]
              : [colors.chambrayApprox, colors.scrimOverlay],
        ),
      ),
    );

    final url = posterUrl;
    if (url == null || url.isEmpty) {
      return buildFallback();
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => ColoredBox(
        color: colors.doveGrayApprox,
        child: Center(
          child: Icon(
            Icons.movie_outlined,
            size: dimens.dim32,
            color: colorScheme.onPrimary.withValues(alpha: 0.4),
          ),
        ),
      ),
      errorWidget: (context, url, error) => buildFallback(),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(dimens.dim32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: colors.badgeScrim,
          padding: EdgeInsets.symmetric(
            horizontal: dimens.dim12,
            vertical: dimens.dim4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                size: dimens.dim15,
                color: colorScheme.onPrimary,
              ),
              SizedBox(width: dimens.dim4),
              Text(
                rating.toStringAsFixed(1),
                style: typography.xSmallSemiBold.copyWith(
                  color: colorScheme.onPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  const _FavoriteBadge({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: colors.badgeScrim,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: dimens.dim32,
              height: dimens.dim32,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(isFavorite),
                    size: dimens.dim18,
                    color: isFavorite
                        ? colors.crimsonApprox
                        : colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

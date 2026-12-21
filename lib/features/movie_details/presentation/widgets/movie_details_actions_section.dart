import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/movie_details.dart';

class MovieDetailsActionsSection extends StatefulWidget {
  const MovieDetailsActionsSection({super.key, required this.details});

  final MovieDetails details;

  @override
  State<MovieDetailsActionsSection> createState() =>
      _MovieDetailsActionsSectionState();
}

class _MovieDetailsActionsSectionState
    extends State<MovieDetailsActionsSection> {
  bool _sharedCheck = false;
  bool _primaryPressed = false;
  bool _sharePressed = false;
  Timer? _resetTimer;

  @override
  void didUpdateWidget(covariant MovieDetailsActionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.id != widget.details.id) {
      _resetTimer?.cancel();
      _sharedCheck = false;
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  static Uri? _parseValidWebUri(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final normalized = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
    if (!uri.isScheme('http') && !uri.isScheme('https')) return null;
    return uri;
  }

  Uri? get _resolvedWebUri {
    final homepageUri = _parseValidWebUri(widget.details.homepage);
    if (homepageUri != null) return homepageUri;

    if (widget.details.id > 0) {
      return Uri.tryParse(
        '${AppString.tmdbMovieWebPrefix}${widget.details.id}',
      );
    }
    return null;
  }

  Future<void> _openHomepage() async {
    final uri = _resolvedWebUri;
    if (uri == null) {
      _showSnackBar(AppString.homepageUnavailable);
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _showSnackBar(AppString.homepageUnavailable);
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(AppString.homepageUnavailable);
      }
    }
  }

  Future<void> _handleShare() async {
    final uri = _resolvedWebUri;
    if (uri == null) return;

    final safeTitle = widget.details.title.trim().isNotEmpty
        ? widget.details.title.trim()
        : AppString.movieDetailsTitle;
    final shareText = '$safeTitle${AppString.shareSeparator}$uri';

    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;

    _resetTimer?.cancel();
    setState(() => _sharedCheck = true);
    _showSnackBar(AppString.linkCopiedToClipboard);

    _resetTimer = Timer(AppConstants.shareFeedbackDuration, () {
      if (mounted) {
        setState(() => _sharedCheck = false);
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pressDuration = reduceMotion
        ? Duration.zero
        : AppConstants.pressScaleDuration;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Listener(
              onPointerDown: (_) => setState(() => _primaryPressed = true),
              onPointerUp: (_) => setState(() => _primaryPressed = false),
              onPointerCancel: (_) => setState(() => _primaryPressed = false),
              child: AnimatedScale(
                scale: _primaryPressed ? 0.97 : 1,
                duration: pressDuration,
                curve: Curves.easeOut,
                child: SizedBox(
                  height: dimens.dim48,
                  child: FilledButton.icon(
                    onPressed: _openHomepage,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.governorBayApprox,
                      foregroundColor: colorScheme.onSecondary,
                      elevation: AppConstants.elevation2,
                      shadowColor: colors.cardShadow,
                      shape: const StadiumBorder(),
                    ),
                    icon: Icon(
                      Icons.open_in_new_rounded,
                      size: dimens.dim20,
                      color: colorScheme.onSecondary,
                    ),
                    label: Text(
                      AppString.visitHomepage,
                      style: typography.smallSemiBold.copyWith(
                        color: colorScheme.onSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: dimens.dim12),
          Expanded(
            flex: 1,
            child: Semantics(
              button: true,
              label: AppString.shareMovie,
              child: Tooltip(
                message: AppString.shareMovie,
                child: Listener(
                  onPointerDown: (_) => setState(() => _sharePressed = true),
                  onPointerUp: (_) => setState(() => _sharePressed = false),
                  onPointerCancel: (_) => setState(() => _sharePressed = false),
                  child: AnimatedScale(
                    scale: _sharePressed ? 0.95 : 1,
                    duration: pressDuration,
                    curve: Curves.easeOut,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _handleShare,
                        customBorder: const StadiumBorder(),
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : AppConstants.stateTransitionDuration,
                          curve: Curves.easeOut,
                          height: dimens.dim48,
                          decoration: ShapeDecoration(
                            color: _sharedCheck
                                ? colors.surfaceContainer
                                : colors.porcelainApprox,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: _sharedCheck
                                    ? colors.governorBayApprox
                                    : colors.outlineVariant,
                                width: dimens.dim1,
                              ),
                            ),
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppConstants.iconSwitchDuration,
                              child: Icon(
                                _sharedCheck
                                    ? Icons.check_rounded
                                    : Icons.share_outlined,
                                key: ValueKey<bool>(_sharedCheck),
                                size: dimens.dim22,
                                color: _sharedCheck
                                    ? colors.governorBayApprox
                                    : colors.mirageApprox,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

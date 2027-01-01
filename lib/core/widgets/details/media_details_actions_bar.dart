import 'dart:async';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/utils/web_url_helper.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

class MediaDetailsActionsBar extends StatelessWidget {
  const MediaDetailsActionsBar({
    super.key,
    required this.mediaId,
    required this.title,
    required this.fallbackTitle,
    required this.fallbackWebPrefix,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.shareTooltip,
    this.onPrimaryPressed,
    this.homepage,
    this.primaryToggled,
    this.showSecondaryHomepageButton = false,
    this.secondaryTooltip,
    this.secondaryIcon,
    this.onSecondaryPressed,
  });

  final int mediaId;
  final String title;
  final String fallbackTitle;
  final String? homepage;
  final String fallbackWebPrefix;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback? onPrimaryPressed;
  final String shareTooltip;
  final bool? primaryToggled;
  final bool showSecondaryHomepageButton;
  final String? secondaryTooltip;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondaryPressed;

  static Future<void> openWebUrl(
    BuildContext context, {
    required String? homepage,
    required int mediaId,
    required String fallbackPrefix,
  }) async {
    final uri = WebUrlHelper.resolveMediaWebUri(
      homepage: homepage,
      mediaId: mediaId,
      fallbackPrefix: fallbackPrefix,
    );
    String unavailableMessage = AppLocalizations.of(
      context,
    )!.homepageUnavailable;
    if (uri == null) {
      context.showSnack(unavailableMessage);
      return;
    }

    final launched = await WebUrlHelper.launchExternalUri(uri);

    if (!launched && context.mounted) {
      context.showSnack(unavailableMessage);
    }
  }

  void _openWebUrl(BuildContext context) {
    openWebUrl(
      context,
      homepage: homepage,
      mediaId: mediaId,
      fallbackPrefix: fallbackWebPrefix,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isPrimaryActive = primaryToggled == true;
    final primaryForeground = isPrimaryActive
        ? colors.governorBayApprox
        : colorScheme.onSecondary;

    final resolvedSecondaryOnPressed =
        onSecondaryPressed ??
        (showSecondaryHomepageButton ? () => _openWebUrl(context) : null);
    final resolvedSecondaryIcon =
        secondaryIcon ??
        (showSecondaryHomepageButton ? Icons.open_in_new_rounded : null);
    final local = AppLocalizations.of(context)!;

    final resolvedSecondaryTooltip = secondaryTooltip ?? local.visitHomepage;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Row(
        children: [
          Expanded(
            flex: AppConstants.primaryActionFlex,
            child: Semantics(
              toggled: primaryToggled,
              child: PressScale(
                child: SizedBox(
                  height: dimens.dim48,
                  child: FilledButton.icon(
                    onPressed: onPrimaryPressed,
                    style: FilledButton.styleFrom(
                      animationDuration: reduceMotion
                          ? Duration.zero
                          : AppConstants.stateTransitionDuration,
                      backgroundColor: isPrimaryActive
                          ? colors.surfaceContainer
                          : colors.governorBayApprox,
                      foregroundColor: primaryForeground,
                      elevation: isPrimaryActive ? 0 : AppConstants.elevation2,
                      shadowColor: colors.cardShadow,
                      side: isPrimaryActive
                          ? BorderSide(
                              color: colors.governorBayApprox,
                              width: dimens.dim1,
                            )
                          : null,
                      shape: const StadiumBorder(),
                    ),
                    icon: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : AppConstants.iconSwitchDuration,
                      child: Icon(
                        primaryIcon,
                        key: ValueKey<IconData>(primaryIcon),
                        size: dimens.dim20,
                        color: primaryForeground,
                      ),
                    ),
                    label: Text(
                      primaryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.smallSemiBold.copyWith(
                        color: primaryForeground,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (resolvedSecondaryOnPressed != null &&
              resolvedSecondaryIcon != null) ...[
            SizedBox(width: dimens.dim12),
            Expanded(
              flex: AppConstants.secondaryActionFlex,
              child: _ActionIconPill(
                tooltip: resolvedSecondaryTooltip,
                icon: resolvedSecondaryIcon,
                onTap: resolvedSecondaryOnPressed,
              ),
            ),
          ],
          SizedBox(width: dimens.dim12),
          Expanded(
            flex: AppConstants.secondaryActionFlex,
            child: _ShareActionPill(
              mediaId: mediaId,
              title: title,
              fallbackTitle: fallbackTitle,
              homepage: homepage,
              fallbackWebPrefix: fallbackWebPrefix,
              tooltip: shareTooltip,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareActionPill extends StatelessWidget {
  const _ShareActionPill({
    required this.mediaId,
    required this.title,
    required this.fallbackTitle,
    required this.fallbackWebPrefix,
    required this.tooltip,
    this.homepage,
  });

  final int mediaId;
  final String title;
  final String fallbackTitle;
  final String? homepage;
  final String fallbackWebPrefix;
  final String tooltip;

  Future<void> _handleShare(BuildContext context) async {
    final uri = WebUrlHelper.resolveMediaWebUri(
      homepage: homepage,
      mediaId: mediaId,
      fallbackPrefix: fallbackWebPrefix,
    );
    final locale = AppLocalizations.of(context)!;
    if (uri == null) {
      context.showSnack(locale.homepageUnavailable);
      return;
    }

    final safeTitle = title.trim().isNotEmpty ? title.trim() : fallbackTitle;
    final shareText = '$safeTitle${locale.shareSeparator}$uri';

    final renderObject = context.findRenderObject();
    final sharePositionOrigin = renderObject is RenderBox && renderObject.hasSize
        ? renderObject.localToGlobal(Offset.zero) & renderObject.size
        : null;

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: safeTitle,
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        context.showSnack(locale.unknownError);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ActionIconPill(
      tooltip: tooltip,
      icon: Icons.share_outlined,
      onTap: () => unawaited(_handleShare(context)),
    );
  }
}

class _ActionIconPill extends StatelessWidget {
  const _ActionIconPill({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: PressScale(
          scale: AppConstants.shareButtonPressScale,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: Container(
                height: dimens.dim48,
                decoration: ShapeDecoration(
                  color: colors.porcelainApprox,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: colors.outlineVariant,
                      width: dimens.dim1,
                    ),
                  ),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: dimens.dim22,
                    color: colors.mirageApprox,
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

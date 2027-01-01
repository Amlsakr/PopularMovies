import 'dart:async';

import 'package:popular_movies/core/widgets/app_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'package:popular_movies/app/theme_cubit.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/context_extensions.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/app_settings_section.dart';
import 'package:popular_movies/core/widgets/app_segmented_control.dart';
import 'package:popular_movies/core/widgets/auth_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/tmdb_account.dart';
import '../cubit/auth_cubit.dart';

Future<void> showAccountProfileSheet(BuildContext context) {
  final authCubit = context.read<AuthCubit>();
  unawaited(authCubit.refreshAccountIfNeeded());
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => BlocProvider<AuthCubit>.value(
      value: authCubit,
      child: AnimatedPadding(
        duration: MediaQuery.disableAnimationsOf(sheetContext)
            ? Duration.zero
            : AppConstants.homeNavTransitionDuration,
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: const AccountProfileSheet(),
      ),
    ),
  );
}

class AccountProfileSheet extends StatefulWidget {
  const AccountProfileSheet({super.key});

  @override
  State<AccountProfileSheet> createState() => _AccountProfileSheetState();
}

class _AccountProfileSheetState extends State<AccountProfileSheet> {
  bool _isSigningOut = false;
  bool _confirming = false;

  Future<void> _handleSignOut(
    BuildContext context, {
    required AuthCubit authCubit,
    required AppLocalizations localization,
  }) async {
    if (_isSigningOut || _confirming) return;
    _confirming = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final dialogColors = dialogContext.colors;
          final dialogColorScheme = Theme.of(dialogContext).colorScheme;
          final dialogTypography = dialogContext.typography;
          return AlertDialog(
            backgroundColor: dialogColorScheme.surface,
            title: Text(
              localization.signOutConfirmTitle,
              style: dialogTypography.largeSemiBold.copyWith(
                color: dialogColors.mirageApprox,
              ),
            ),
            content: Text(
              localization.signOutConfirmBody,
              style: dialogTypography.smallRegular.copyWith(
                color: dialogColors.rhinoApprox,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: dialogColors.mutedText,
                ),
                child: Text(localization.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: dialogColorScheme.error,
                ),
                child: Text(localization.authSignOut),
              ),
            ],
          );
        },
      );

      if (confirmed != true || !mounted) return;
      setState(() => _isSigningOut = true);
      try {
        await authCubit.logout();
      } finally {
        if (mounted) {
          setState(() => _isSigningOut = false);
        }
      }
    } finally {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCubit = _maybeReadCubit<ThemeCubit>(context);
    final localeCubit = _maybeReadCubit<LocaleCubit>(context);
    Future<void> changeLanguage(LanguageType type) async {
      if (localeCubit == null) return;
      final saved = await localeCubit.setLocale(type);
      if (!saved && context.mounted) {
        context.showSnack(AppLocalizations.of(context)!.languageSaveFailed);
      }
    }

    final activeLocale =
        Localizations.maybeLocaleOf(context) ?? const Locale('en');
    final isAr = activeLocale.languageCode == 'ar';
    final localization = AppLocalizations.of(context)!;
    final authCubit = context.read<AuthCubit>();
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          !current.isAuthenticated &&
          !current.isGuest,
      listener: (context, _) {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        }
      },
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Subtle recessed background card peek
              Container(
                margin: EdgeInsets.symmetric(horizontal: dimens.dim16),
                height: dimens.dim12,
                decoration: BoxDecoration(
                  color:
                      (isDark
                              ? colors.surfaceContainer
                              : colors.porcelainApprox)
                          .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(dimens.dim15),
                  ),
                ),
              ),
              // Main rounded settings sheet
              Flexible(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(dimens.dim22),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.5),
                        width: dimens.dim1,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.cardShadow.withValues(alpha: 0.25),
                        blurRadius: dimens.dim24,
                        offset: Offset(0, -dimens.dim4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SheetHeader(
                        title: localization.settingsTitle,
                        closeTooltip: localization.closeSettings,
                        onClose: () => Navigator.of(context).pop(),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(dimens.dim24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BlocBuilder<AuthCubit, AuthState>(
                                buildWhen: (a, b) =>
                                    a.isAuthenticated != b.isAuthenticated ||
                                    a.account != b.account ||
                                    a.isAccountLoading != b.isAccountLoading ||
                                    a.accountErrorMessage !=
                                        b.accountErrorMessage,
                                builder: (context, state) {
                                  final account = state.account;
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Center(
                                        child: state.isAuthenticated
                                            ? _AccountAvatarSection(
                                                account: account,
                                                onCameraTap: () =>
                                                    _showPhotoManagedSnackBar(
                                                      context,
                                                      localization:
                                                          localization,
                                                    ),
                                              )
                                            : AppAvatar(
                                                size: dimens.dim112,
                                                backgroundColor:
                                                    colors.surfaceContainer,
                                                foregroundColor:
                                                    colors.mutedText,
                                                border: Border.all(
                                                  color: colors.outlineVariant,
                                                  width: dimens.dim2,
                                                ),
                                                iconSize: dimens.dim48,
                                              ),
                                      ),
                                      SizedBox(height: dimens.dim24),
                                      if (state.isAuthenticated) ...[
                                        _AccountFieldBlock(
                                          label: localization.nameLabel,
                                          value:
                                              (account?.displayName
                                                      .trim()
                                                      .isNotEmpty ??
                                                  false)
                                              ? account!.displayName
                                              : localization.userFallback,
                                        ),
                                        if (account != null &&
                                            account.username
                                                .trim()
                                                .isNotEmpty) ...[
                                          SizedBox(height: dimens.dim16),
                                          _AccountFieldBlock(
                                            label: localization.usernameLabel,
                                            value:
                                                '@${account.username.trim()}',
                                            isLtrIsolated: true,
                                          ),
                                        ],
                                        if (account != null &&
                                            account.id > 0) ...[
                                          SizedBox(height: dimens.dim16),
                                          _AccountIdRow(
                                            label: localization.accountIdLabel,
                                            accountId: '#${account.id}',
                                          ),
                                        ] else if (state.isAccountLoading) ...[
                                          SizedBox(height: dimens.dim16),
                                          _AccountLoadingRow(
                                            label: localization
                                                .authLoadingAccountDetails,
                                          ),
                                        ] else if (state.accountErrorMessage !=
                                            null) ...[
                                          SizedBox(height: dimens.dim16),
                                          _AccountErrorBlock(
                                            message: localizeMessage(
                                              state.accountErrorMessage!,
                                              localization,
                                            ),
                                            onRetry:
                                                authCubit.refreshAccountDetails,
                                          ),
                                        ],
                                      ] else ...[
                                        Text(
                                          localization.authBrowsingAsGuest,
                                          style: typography.largeSemiBold
                                              .copyWith(
                                                color: colors.mirageApprox,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: dimens.dim6),
                                        Text(
                                          localization.authGuestProfileHint,
                                          style: typography.smallRegular
                                              .copyWith(
                                                color: colors.mutedText,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: dimens.dim16),
                                        Divider(
                                          height: dimens.dim1,
                                          thickness: dimens.dim1,
                                          color: colors.outlineVariant
                                              .withValues(alpha: 0.6),
                                        ),
                                      ],
                                      SizedBox(height: dimens.dim16),
                                    ],
                                  );
                                },
                              ),
                              AppSegmentedControl(
                                label: localization.themeLabel,
                                firstOption: AppSegmentedOption(
                                  label: localization.themeLight,
                                  icon: Icons.light_mode_outlined,
                                  isSelected: !isDark,
                                  onTap: () => unawaited(
                                    themeCubit?.setThemeMode(ThemeMode.light) ??
                                        Future<void>.value(),
                                  ),
                                ),
                                secondOption: AppSegmentedOption(
                                  label: localization.themeDark,
                                  icon: Icons.dark_mode_outlined,
                                  isSelected: isDark,
                                  onTap: () => unawaited(
                                    themeCubit?.setThemeMode(ThemeMode.dark) ??
                                        Future<void>.value(),
                                  ),
                                ),
                              ),
                              SizedBox(height: dimens.dim16),
                              AppSegmentedControl(
                                label: localization.languageSettingLabel,
                                firstOption: AppSegmentedOption(
                                  label: localization.languageEnglish,
                                  isSelected: !isAr,
                                  onTap: () => unawaited(
                                    changeLanguage(LanguageType.english),
                                  ),
                                ),
                                secondOption: AppSegmentedOption(
                                  label: localization.languageArabic,
                                  isSelected: isAr,
                                  onTap: () => unawaited(
                                    changeLanguage(LanguageType.arabic),
                                  ),
                                ),
                              ),
                              SizedBox(height: dimens.dim24),
                              BlocSelector<AuthCubit, AuthState, bool>(
                                selector: (state) => state.isAuthenticated,
                                builder: (context, authenticated) =>
                                    authenticated
                                    ? AuthButton(
                                        label: localization.authSignOut,
                                        background: isDark
                                            ? colors.surfaceContainer
                                            : colors.porcelainApprox,
                                        foreground: colorScheme.error,
                                        isLoading: _isSigningOut,
                                        onPressed: () => unawaited(
                                          _handleSignOut(
                                            context,
                                            authCubit: authCubit,
                                            localization: localization,
                                          ),
                                        ),
                                      )
                                    : AuthButton(
                                        label: localization.authSignInWithTmdb,
                                        icon: Icons.login_rounded,
                                        background: colors.shirazApprox,
                                        foreground: colorScheme.onPrimary,
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          unawaited(
                                            authCubit.signInFromGuest(),
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPhotoManagedSnackBar(
    BuildContext context, {
    required AppLocalizations localization,
  }) {
    context.showSnack(localization.profilePhotoManagedOnTmdb);
  }
}

T? _maybeReadCubit<T>(BuildContext context) => context.maybeRead<T>();

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    required this.closeTooltip,
    required this.onClose,
  });

  final String title;
  final String closeTooltip;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        dimens.dim24,
        dimens.dim12,
        dimens.dim24,
        dimens.dim16,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
            width: dimens.dim1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dimens.dim48,
            height: dimens.dim4,
            decoration: BoxDecoration(
              color: colors.mutedText,
              borderRadius: BorderRadius.circular(dimens.dim2),
            ),
          ),
          SizedBox(height: dimens.dim12),
          Row(
            children: [
              SizedBox(
                width: dimens.dim32,
                height: dimens.dim32,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: closeTooltip,
                  onPressed: onClose,
                  icon: Icon(
                    Icons.close_rounded,
                    size: dimens.dim20,
                    color: colors.mutedText,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: typography.largeSemiBold.copyWith(
                    color: colors.mirageApprox,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(width: dimens.dim32, height: dimens.dim32),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountAvatarSection extends StatelessWidget {
  const _AccountAvatarSection({
    required this.account,
    required this.onCameraTap,
  });

  final TmdbAccount? account;
  final VoidCallback onCameraTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = dimens.dim112;
    final localization = AppLocalizations.of(context)!;

    return Semantics(
      label: localization.profilePhotoLabel,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? colors.surfaceContainer : colors.porcelainApprox,
              border: Border.all(
                color: isDark ? colors.porcelainApprox : colorScheme.surface,
                width: dimens.dim4,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.cardShadow.withValues(alpha: 0.25),
                  blurRadius: dimens.dim12,
                  offset: Offset(0, dimens.dim4),
                ),
              ],
            ),
            child: AppAvatar(
              initial: account?.initial,
              imageUrl: account?.avatarUrl,
              size: size - dimens.dim8,
            ),
          ),
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: Material(
              color: isDark ? colors.surfaceContainer : colors.porcelainApprox,
              shape: CircleBorder(
                side: BorderSide(
                  color: colorScheme.surface,
                  width: dimens.dim2,
                ),
              ),
              child: Tooltip(
                message: localization.profilePhotoLabel,
                child: Semantics(
                  button: true,
                  label: localization.profilePhotoLabel,
                  child: InkWell(
                    onTap: onCameraTap,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: dimens.dim34,
                      height: dimens.dim34,
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: dimens.dim18,
                        color: colors.mirageApprox,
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

class _AccountFieldBlock extends StatelessWidget {
  const _AccountFieldBlock({
    required this.label,
    required this.value,
    this.isLtrIsolated = false,
  });

  final String label;
  final String value;
  final bool isLtrIsolated;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    final valueText = Text(
      value,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: typography.mediumSemiBold.copyWith(color: colors.mirageApprox),
    );

    return AppSettingsSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: typography.xSmallSemiBold.copyWith(color: colors.mutedText),
          ),
          SizedBox(height: dimens.dim4),
          if (isLtrIsolated)
            Directionality(textDirection: TextDirection.ltr, child: valueText)
          else
            valueText,
        ],
      ),
    );
  }
}

class _AccountIdRow extends StatelessWidget {
  const _AccountIdRow({required this.label, required this.accountId});

  final String label;
  final String accountId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return AppSettingsSection(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: typography.xSmallSemiBold.copyWith(
                color: colors.mutedText,
              ),
            ),
          ),
          SizedBox(width: dimens.dim12),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                accountId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.xSmallSemiBold.copyWith(
                  color: colors.governorBayApprox,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountLoadingRow extends StatelessWidget {
  const _AccountLoadingRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return AppSettingsSection(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: dimens.dim14,
            height: dimens.dim14,
            child: CircularProgressIndicator(
              strokeWidth: dimens.dim2,
              valueColor: AlwaysStoppedAnimation<Color>(
                colors.governorBayApprox,
              ),
            ),
          ),
          SizedBox(width: dimens.dim8),
          Flexible(
            child: Text(
              label,
              style: typography.xSmallRegular.copyWith(color: colors.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountErrorBlock extends StatelessWidget {
  const _AccountErrorBlock({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return AppSettingsSection(
      child: Column(
        children: [
          Text(
            message,
            style: typography.xSmallRegular.copyWith(color: colors.mutedText),
            textAlign: TextAlign.center,
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(
              Icons.refresh_rounded,
              size: dimens.dim16,
              color: colors.governorBayApprox,
            ),
            label: Text(
              AppLocalizations.of(context)!.retry,
              style: typography.xSmallSemiBold.copyWith(
                color: colors.governorBayApprox,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

class HomeNavigationBar extends StatelessWidget {
  const HomeNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBgColor = isDark ? colors.mysticApprox : colorScheme.surface;
    final unselectedFilter = ColorFilter.mode(colors.outline, BlendMode.srcIn);
    final selectedFilter = ColorFilter.mode(
      colors.governorBayApprox,
      BlendMode.srcIn,
    );

    final items = [
      _NavDestinationData(
        label: AppString.navHome,
        icon: SvgPicture.asset(
          'assets/icons/home_icon_selected.svg',
          width: dimens.dim24,
          height: dimens.dim24,
          colorFilter: unselectedFilter,
        ),
        selectedIcon: SvgPicture.asset(
          'assets/icons/home_icon_selected.svg',
          width: dimens.dim24,
          height: dimens.dim24,
          colorFilter: selectedFilter,
        ),
      ),
      const _NavDestinationData(
        label: AppString.navFavorites,
        icon: Icon(Icons.favorite_rounded),
        selectedIcon: Icon(Icons.favorite_rounded),
      ),
      _NavDestinationData(
        label: AppString.navNotifications,
        icon: SvgPicture.asset(
          'assets/icons/notification_icon_selected.svg',
          width: dimens.dim20,
          height: dimens.dim24,
          colorFilter: unselectedFilter,
        ),
        selectedIcon: SvgPicture.asset(
          'assets/icons/notification_icon_selected.svg',
          width: dimens.dim20,
          height: dimens.dim24,
          colorFilter: selectedFilter,
        ),
      ),
      _NavDestinationData(
        label: AppString.navProfile,
        icon: Icon(Icons.person_rounded, size: dimens.dim24),
        selectedIcon: Icon(Icons.person_rounded, size: dimens.dim24),
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          dimens.dim24,
          0,
          dimens.dim24,
          dimens.dim20,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.porcelainApprox,
            borderRadius: BorderRadius.circular(dimens.dim32),
            boxShadow: [
              BoxShadow(
                color: colors.navBarShadow,
                blurRadius: dimens.dim22,
                offset: Offset(0, dimens.dim8),
              ),
            ],
          ),
          child: SizedBox(
            height: dimens.dim64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var index = 0; index < items.length; index++)
                  _NavDestinationItem(
                    data: items[index],
                    isSelected: index == selectedIndex,
                    selectedBackgroundColor: selectedBgColor,
                    onTap: () => onDestinationSelected(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestinationData {
  const _NavDestinationData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final Widget icon;
  final Widget selectedIcon;
}

class _NavDestinationItem extends StatelessWidget {
  const _NavDestinationItem({
    required this.data,
    required this.isSelected,
    required this.selectedBackgroundColor,
    required this.onTap,
  });

  final _NavDestinationData data;
  final bool isSelected;
  final Color selectedBackgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: data.label,
        child: InkResponse(
          onTap: onTap,
          radius: dimens.dim30,
          child: Center(
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: dimens.dim40,
              height: dimens.dim40,
              decoration: BoxDecoration(
                color: isSelected
                    ? selectedBackgroundColor
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    size: dimens.dim24,
                    color: isSelected
                        ? colors.governorBayApprox
                        : colors.outline,
                  ),
                  child: isSelected ? data.selectedIcon : data.icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

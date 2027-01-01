import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/horizontal_media_state_view.dart';

/// Shared loading, empty, error, pagination, and horizontal-list behavior.
class HorizontalMediaList<T> extends StatelessWidget {
  const HorizontalMediaList({
    super.key,
    required this.items,
    required this.isLoading,
    required this.errorMessage,
    required this.emptyMessage,
    required this.placeholderCount,
    required this.placeholderBuilder,
    required this.itemBuilder,
    required this.onRetry,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.scrollController,
    this.paginationThreshold = 0,
    this.errorLayout = Axis.horizontal,
  });

  final List<T> items;
  final bool isLoading;
  final String? errorMessage;
  final String emptyMessage;
  final int placeholderCount;
  final WidgetBuilder placeholderBuilder;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback? onRetry;
  final bool isLoadingMore;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final ScrollController? scrollController;
  final double paginationThreshold;
  final Axis errorLayout;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    if (isLoading) {
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
        itemCount: placeholderCount,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (context, _) => placeholderBuilder(context),
      );
    }

    if (errorMessage != null) {
      return HorizontalMediaStateView(
        message: errorMessage!,
        onRetry: onRetry,
        errorLayout: errorLayout,
        padding: errorLayout == Axis.vertical
            ? EdgeInsets.symmetric(horizontal: dimens.dim24)
            : null,
      );
    }

    if (items.isEmpty) {
      return HorizontalMediaStateView(message: emptyMessage);
    }

    final itemCount = items.length + (isLoadingMore ? 1 : 0);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (hasMore &&
            !isLoadingMore &&
            onLoadMore != null &&
            notification.metrics.axis == Axis.horizontal &&
            (notification is ScrollUpdateNotification ||
                notification is OverscrollNotification) &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - paginationThreshold) {
          onLoadMore!();
        }
        return false;
      },
      child: ListView.separated(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (context, index) {
          if (index >= items.length) return placeholderBuilder(context);
          return itemBuilder(context, items[index], index);
        },
      ),
    );
  }
}

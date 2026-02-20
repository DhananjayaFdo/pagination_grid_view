import 'package:flutter/material.dart';

/// A grid view widget with built-in pagination support.
///
/// Automatically loads more items when the user scrolls near the bottom.
/// Supports pull-to-refresh, custom loading indicators, empty states, and error handling.
///
/// Example:
/// ```dart
/// PaginationGridView<Product>(
///   items: products,
///   onLoadMore: () async {
///     final newProducts = await fetchMoreProducts();
///     setState(() => products.addAll(newProducts));
///   },
///   itemBuilder: (context, product, index) => ProductCard(product),
///   crossAxisCount: 2,
///   hasMoreData: hasMoreProducts,
/// )
/// ```
class PaginationGridView<T> extends StatefulWidget {
  /// List of items to display
  final List<T> items;

  /// Builder for each grid item
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Called when more data needs to be loaded
  final Future<void> Function() onLoadMore;

  /// Whether there is more data to load
  final bool hasMoreData;

  /// Number of columns in the grid
  final int crossAxisCount;

  /// Aspect ratio of each grid item (width/height)
  final double childAspectRatio;

  /// Spacing between grid items horizontally
  final double crossAxisSpacing;

  /// Spacing between grid items vertically
  final double mainAxisSpacing;

  /// Whether pull-to-refresh is enabled
  final bool enablePullToRefresh;

  /// Called when user pulls to refresh
  final Future<void> Function()? onRefresh;

  /// Whether data is currently loading
  final bool isLoading;

  /// Widget shown when loading more items at the bottom
  final Widget? loadingWidget;

  /// Widget shown when the list is empty
  final Widget? emptyWidget;

  /// Widget shown when there's an error
  final Widget? errorWidget;

  /// Whether there's an error
  final bool hasError;

  /// Padding around the grid
  final EdgeInsetsGeometry? padding;

  /// How close to the bottom before triggering load more (0.0 to 1.0)
  final double loadMoreThreshold;

  /// Whether to show a loading indicator at the bottom
  final bool showLoadingAtBottom;

  /// Custom scroll controller
  final ScrollController? scrollController;

  /// Scroll physics
  final ScrollPhysics? physics;

  /// Whether to shrink wrap the grid
  final bool shrinkWrap;

  /// Primary scroll view
  final bool? primary;

  /// Reverse the grid
  final bool reverse;

  /// Max cross-axis extent for each item
  final double? maxCrossAxisExtent;

  /// Main axis extent for each item
  final double? mainAxisExtent;

  const PaginationGridView({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.hasMoreData,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.0,
    this.crossAxisSpacing = 10.0,
    this.mainAxisSpacing = 10.0,
    this.enablePullToRefresh = true,
    this.onRefresh,
    this.isLoading = false,
    this.loadingWidget,
    this.emptyWidget,
    this.errorWidget,
    this.hasError = false,
    this.padding,
    this.loadMoreThreshold = 0.8,
    this.showLoadingAtBottom = true,
    this.scrollController,
    this.physics,
    this.shrinkWrap = false,
    this.primary,
    this.reverse = false,
    this.maxCrossAxisExtent,
    this.mainAxisExtent,
  });

  @override
  State<PaginationGridView<T>> createState() => _PaginationGridViewState<T>();
}

class _PaginationGridViewState<T> extends State<PaginationGridView<T>> {
  late ScrollController _scrollController;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore || !widget.hasMoreData || widget.isLoading) return;

    final scrollPosition = _scrollController.position;
    final threshold = scrollPosition.maxScrollExtent * widget.loadMoreThreshold;

    if (scrollPosition.pixels >= threshold) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    try {
      await widget.onLoadMore();
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  Future<void> _onRefresh() async {
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
    }
  }

  Widget _buildGrid() {
    // Show error widget
    if (widget.hasError && widget.errorWidget != null) {
      return Center(child: widget.errorWidget);
    }

    // Show empty widget
    if (widget.items.isEmpty && !widget.isLoading) {
      return Center(
        child: widget.emptyWidget ??
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No items found',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
      );
    }

    // Show initial loading
    if (widget.items.isEmpty && widget.isLoading) {
      return Center(
        child: widget.loadingWidget ?? const CircularProgressIndicator(),
      );
    }

    // Build grid with items
    return ListView(
      padding: widget.padding ?? const EdgeInsets.all(16),
      controller: _scrollController,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      primary: widget.primary,
      reverse: widget.reverse,
      children: [
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.crossAxisCount,
            childAspectRatio: widget.childAspectRatio,
            crossAxisSpacing: widget.crossAxisSpacing,
            mainAxisSpacing: widget.mainAxisSpacing,
            mainAxisExtent: widget.mainAxisExtent,
          ),
          itemCount: widget.items.length,
          itemBuilder: (context, index) {
            return widget.itemBuilder(context, widget.items[index], index);
          },
        ),
        if (widget.showLoadingAtBottom)
          widget.isLoading
              ? SizedBox(
                  width: double.maxFinite,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: widget.loadingWidget ?? CircularProgressIndicator(),
                    ),
                  ),
                )
              : SizedBox.shrink(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.enablePullToRefresh && widget.onRefresh != null) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: _buildGrid(),
      );
    }

    return _buildGrid();
  }
}

/// A grid view with custom max cross-axis extent instead of fixed count.
///
/// Useful for responsive layouts where you want items to have a maximum width
/// but allow more columns on wider screens.
///
/// Example:
/// ```dart
/// PaginationGridView.extent(
///   items: products,
///   onLoadMore: () async => loadMore(),
///   itemBuilder: (context, product, index) => ProductCard(product),
///   maxCrossAxisExtent: 200,
///   hasMoreData: hasMore,
/// )
/// ```
class PaginationGridViewExtent<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onLoadMore;
  final bool hasMoreData;
  final double maxCrossAxisExtent;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final bool enablePullToRefresh;
  final Future<void> Function()? onRefresh;
  final bool isLoading;
  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final Widget? errorWidget;
  final bool hasError;
  final EdgeInsetsGeometry? padding;
  final double loadMoreThreshold;
  final bool showLoadingAtBottom;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool? primary;
  final bool reverse;

  const PaginationGridViewExtent({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.hasMoreData,
    this.maxCrossAxisExtent = 200,
    this.childAspectRatio = 1.0,
    this.crossAxisSpacing = 10.0,
    this.mainAxisSpacing = 10.0,
    this.enablePullToRefresh = true,
    this.onRefresh,
    this.isLoading = false,
    this.loadingWidget,
    this.emptyWidget,
    this.errorWidget,
    this.hasError = false,
    this.padding,
    this.loadMoreThreshold = 0.8,
    this.showLoadingAtBottom = true,
    this.scrollController,
    this.physics,
    this.shrinkWrap = false,
    this.primary,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = (constraints.maxWidth / maxCrossAxisExtent).floor();
        return PaginationGridView<T>(
          items: items,
          itemBuilder: itemBuilder,
          onLoadMore: onLoadMore,
          hasMoreData: hasMoreData,
          crossAxisCount: crossAxisCount.clamp(1, 10),
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
          enablePullToRefresh: enablePullToRefresh,
          onRefresh: onRefresh,
          isLoading: isLoading,
          loadingWidget: loadingWidget,
          emptyWidget: emptyWidget,
          errorWidget: errorWidget,
          hasError: hasError,
          padding: padding,
          loadMoreThreshold: loadMoreThreshold,
          showLoadingAtBottom: showLoadingAtBottom,
          scrollController: scrollController,
          physics: physics,
          shrinkWrap: shrinkWrap,
          primary: primary,
          reverse: reverse,
        );
      },
    );
  }
}

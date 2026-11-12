import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/context_extensions.dart';
import '../network/network_exception.dart';
import '../riverpod/paginated_state.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'app_error.dart';
import '../responsive/responsive.dart';
import 'buttons.dart';
import 'icons.dart';
import 'smooth_reveal.dart';

/// The one wrapper for paged lists: give it a `PaginationMixin`
/// ViewModel's state (`core/riverpod/pagination_mixin.dart`) and how to
/// draw an item, and it handles the rest —
///
/// * first load → [loadingBuilder] (a skeleton; a spinner by default);
/// * failure → [errorBuilder], by default `AppError` with the server's
///   message and [onRetry];
/// * nothing found → [emptyBuilder];
/// * items → a lazy list (or a grid, with [gridDelegate]): only what's on
///   screen is built, and building the last item asks for the next page
///   via [onLoadMore] while the server says there's more;
/// * next page loading → [loadingMoreBuilder] after the items.
///
/// While a refresh reloads, the items already shown stay on screen.
///
/// This is the sliver form, for a list under other content in a
/// `CustomScrollView` (a title, filters…); [AppPaginatedListView] is the
/// ready-made scrolling screen around it.
///
/// ```dart
/// AppPaginatedSliver<PostEntity>(
///   state: ref.watch(postsProvider),
///   onLoadMore: () => ref.read(postsProvider.notifier).loadMore(),
///   onRetry: () => ref.invalidate(postsProvider),
///   itemBuilder: (context, post, index) => PostCard(post: post),
/// )
/// ```
class AppPaginatedSliver<T> extends StatelessWidget {
  const AppPaginatedSliver({
    super.key,
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    this.onRetry,
    this.itemSpacing = 0,
    this.separator,
    this.gridDelegate,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.loadingMoreBuilder,
  });

  final AsyncValue<PaginatedState<T>> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;

  /// Shown on the default error view; usually `ref.invalidate(provider)`.
  final VoidCallback? onRetry;

  /// Space between list items (grids space via [gridDelegate]).
  final double itemSpacing;

  /// Drawn between list items (e.g. a hairline divider) instead of
  /// [itemSpacing].
  final Widget? separator;

  /// Lays the items out as a grid instead of a list.
  final SliverGridDelegate? gridDelegate;

  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final Widget Function(BuildContext context, Object error)? errorBuilder;
  final WidgetBuilder? loadingMoreBuilder;

  @override
  Widget build(BuildContext context) {
    final page = state.value;
    if (page == null) {
      final error = state.error;
      final Widget child;
      if (error != null) {
        child =
            errorBuilder?.call(context, error) ??
            AppError(
              message: error is AppException
                  ? error.message
                  : context.l10n.somethingWentWrong,
              onRetry: onRetry,
            );
      } else {
        child = loadingBuilder?.call(context) ?? const _Spinner();
      }
      return SliverToBoxAdapter(child: child);
    }

    // Loaded (items or the empty message): fades in over the placeholder.
    if (page.items.isEmpty) {
      return SliverFadeIn(
        sliver: SliverToBoxAdapter(
          child: emptyBuilder?.call(context) ?? const SizedBox.shrink(),
        ),
      );
    }

    final items = page.items;
    Widget item(BuildContext context, int index) {
      if (index == items.length - 1 &&
          page.hasMore &&
          !page.isLoadingMore &&
          // After a failure, only the retry below asks again.
          !page.loadMoreFailed) {
        // After this frame: loading more changes provider state.
        WidgetsBinding.instance.addPostFrameCallback((_) => onLoadMore());
      }
      return itemBuilder(context, items[index], index);
    }

    final delegate = gridDelegate;
    // Wide (a tablet, a computer): the rows two side by side, so a list
    // fills the page instead of a stretched single column.
    if (delegate == null) {
      return SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.crossAxisExtent >= wideListWidth ? 2 : 1;
          if (columns == 1) return _single(item, page.isLoadingMore, context);
          final rows = (items.length + columns - 1) ~/ columns;
          Widget row(BuildContext context, int r) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 16),
                Expanded(
                  child: r * columns + c < items.length
                      ? item(context, r * columns + c)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          );
          final list = SliverList.separated(
            itemCount: rows,
            itemBuilder: row,
            separatorBuilder: (_, _) =>
                separator ??
                SizedBox(height: itemSpacing > 0 ? itemSpacing : 12),
          );
          return _withLoadingMore(list, page.isLoadingMore, context);
        },
      );
    }
    return _withLoadingMore(
      SliverGrid.builder(
        gridDelegate: delegate,
        itemCount: items.length,
        itemBuilder: item,
      ),
      page.isLoadingMore,
      context,
    );
  }

  /// A list this wide or wider shows its rows two side by side.
  static const wideListWidth = 760.0;

  Widget _single(
    Widget Function(BuildContext, int) item,
    bool loadingMore,
    BuildContext context,
  ) {
    final count = state.value!.items.length;
    final Widget list = separator != null || itemSpacing > 0
        ? SliverList.separated(
            itemCount: count,
            itemBuilder: item,
            separatorBuilder: (_, _) =>
                separator ?? SizedBox(height: itemSpacing),
          )
        : SliverList.builder(itemCount: count, itemBuilder: item);
    return _withLoadingMore(list, loadingMore, context);
  }

  /// The list with the next page's spinner — or, after a failed page,
  /// Retry — under it. One stable shape (they come and go inside it), so
  /// loading the next page never fades the list in again.
  Widget _withLoadingMore(Widget list, bool loadingMore, BuildContext context) {
    final page = state.value!;
    return SliverFadeIn(
      sliver: SliverMainAxisGroup(
        slivers: [
          list,
          if (loadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: itemSpacing),
                child: loadingMoreBuilder?.call(context) ?? const _Spinner(),
              ),
            )
          else if (page.hasMore && page.loadMoreFailed)
            SliverToBoxAdapter(child: LoadMoreRetry(onRetry: onLoadMore)),
        ],
      ),
    );
  }
}

/// A scrolling screen of a paged list: optional [header] slivers (title,
/// intro, filters…) above an [AppPaginatedSliver], with the same
/// options, inside [padding]. [onRefresh] adds pull-to-refresh.
///
/// ```dart
/// AppPaginatedListView<PostEntity>(
///   state: ref.watch(postsProvider),
///   onLoadMore: () => ref.read(postsProvider.notifier).loadMore(),
///   onRefresh: () => ref.read(postsProvider.notifier).refreshList(),
///   header: [SliverToBoxAdapter(child: PageTopBar(title: 'Posts'))],
///   itemBuilder: (context, post, index) => PostCard(post: post),
/// )
/// ```
class AppPaginatedListView<T> extends StatelessWidget {
  const AppPaginatedListView({
    super.key,
    required this.state,
    required this.itemBuilder,
    required this.onLoadMore,
    this.onRetry,
    this.onRefresh,
    this.header = const [],
    this.padding = EdgeInsets.zero,
    this.itemSpacing = 0,
    this.separator,
    this.gridDelegate,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.loadingMoreBuilder,
    this.controller,
    this.shrinkWrap = false,
  });

  final AsyncValue<PaginatedState<T>> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  /// Slivers above the list, scrolling with it.
  final List<Widget> header;

  /// Around the list (not the [header]).
  final EdgeInsetsGeometry padding;
  final double itemSpacing;
  final Widget? separator;
  final SliverGridDelegate? gridDelegate;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final Widget Function(BuildContext context, Object error)? errorBuilder;
  final WidgetBuilder? loadingMoreBuilder;
  final ScrollController? controller;

  /// Only as tall as its content (up to the space given) — for a list in
  /// a bottom sheet that should fit what it shows.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final scroll = CustomScrollView(
      controller: controller,
      shrinkWrap: shrinkWrap,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        ...header,
        SliverLayoutBuilder(
          // On a wide screen the list sits centred at the page's content
          // width, lined up with its header.
          builder: (context, constraints) {
            final side =
                (constraints.crossAxisExtent -
                    ResponsiveValue.contentMaxWidth(context)) /
                2;
            return SliverPadding(
              padding: side > 0
                  ? EdgeInsets.symmetric(horizontal: side)
                  : EdgeInsets.zero,
              sliver: SliverPadding(
                padding: padding,
                sliver: AppPaginatedSliver<T>(
                  state: state,
                  itemBuilder: itemBuilder,
                  onLoadMore: onLoadMore,
                  onRetry: onRetry,
                  itemSpacing: itemSpacing,
                  separator: separator,
                  gridDelegate: gridDelegate,
                  loadingBuilder: loadingBuilder,
                  emptyBuilder: emptyBuilder,
                  errorBuilder: errorBuilder,
                  loadingMoreBuilder: loadingMoreBuilder,
                ),
              ),
            );
          },
        ),
      ],
    );
    final refresh = onRefresh;
    return refresh == null
        ? scroll
        : RefreshIndicator(
            color: CustomColors.goldInk,
            onRefresh: refresh,
            child: scroll,
          );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 16),
    child: Center(child: Spinner(size: 22)),
  );
}

/// Under a list whose next page failed: what happened and a way to ask
/// again.
class LoadMoreRetry extends StatelessWidget {
  const LoadMoreRetry({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FadeIn(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  l10n.loadMoreFailed,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.small.copyWith(color: CustomColors.ink3),
                ),
              ),
              Gaps.x12,
              AppButton(
                variant: ButtonVariant.soft,
                size: ButtonSize.sm,
                icon: AppIcon.refresh,
                label: l10n.retry,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The end of a paged list that isn't an [AppPaginatedSliver] — rows in a
/// `Column`, grouped by day, inside another page's scroll. Put it right
/// after the last row: when it comes within [threshold] of the bottom of
/// the scroll view it asks for the next page ([onLoadMore]) while
/// [hasMore]; shows [loading] (a spinner by default) while that page
/// loads and, after a failed page, [LoadMoreRetry] — the rows already
/// loaded stay. Asks again only once the last page is in (or on Retry),
/// so it never doubles a request.
class LoadMoreFooter extends StatefulWidget {
  const LoadMoreFooter({
    super.key,
    required this.hasMore,
    required this.isLoadingMore,
    required this.failed,
    required this.onLoadMore,
    this.loading,
    this.threshold = 400,
  });

  /// From a `PaginationMixin` ViewModel's state.
  LoadMoreFooter.of(
    PaginatedState<Object?> state, {
    Key? key,
    required VoidCallback onLoadMore,
    Widget? loading,
  }) : this(
         key: key,
         hasMore: state.hasMore,
         isLoadingMore: state.isLoadingMore,
         failed: state.loadMoreFailed,
         onLoadMore: onLoadMore,
         loading: loading,
       );

  final bool hasMore;
  final bool isLoadingMore;

  /// The last next page failed: only Retry asks again.
  final bool failed;
  final VoidCallback onLoadMore;
  final Widget? loading;

  /// How far below the visible part it may be and still load.
  final double threshold;

  @override
  State<LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<LoadMoreFooter> {
  ScrollPosition? _position;

  bool get _wants => widget.hasMore && !widget.isLoadingMore && !widget.failed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_schedule);
      next?.addListener(_schedule);
      _position = next;
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_schedule);
    super.dispose();
  }

  var _scheduled = false;

  /// Measured after the frame: a scroll can be reported mid-layout, and
  /// loading more changes provider state.
  void _schedule() {
    if (_scheduled || !_wants) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _check();
    });
  }

  /// In (or near) view: ask for the next page.
  void _check() {
    if (!mounted || !_wants) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    final viewport = scrollable?.context.findRenderObject();
    if (viewport is RenderBox && viewport.hasSize) {
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      if (top > viewport.size.height + widget.threshold) return;
    }
    widget.onLoadMore();
  }

  @override
  Widget build(BuildContext context) {
    // After this frame: the footer has its place by then.
    _schedule();
    if (widget.isLoadingMore) return widget.loading ?? const _Spinner();
    if (widget.hasMore && widget.failed) {
      return LoadMoreRetry(onRetry: widget.onLoadMore);
    }
    // Something to measure while there's more; nothing once it's all in.
    return const SizedBox(height: 1);
  }
}

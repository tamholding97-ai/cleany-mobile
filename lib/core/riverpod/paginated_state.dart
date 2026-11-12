import 'package:equatable/equatable.dart';

/// State for a `PaginationMixin`-backed ViewModel: the accumulated items
/// across all loaded pages, plus enough metadata to know whether/how to
/// load more.
class PaginatedState<T> extends Equatable {
  const PaginatedState({
    required this.items,
    required this.page,
    required this.hasMore,
    this.total = 0,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<T> items;
  final int page;
  final bool hasMore;

  /// Across every page, as the server counts it.
  final int total;
  final bool isLoadingMore;

  /// The last next page failed: lists stop asking on their own (they'd
  /// ask again every frame) and offer a retry instead.
  final bool loadMoreFailed;

  /// The list's sorts and filters, as the server sent them.

  PaginatedState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    int? total,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => PaginatedState<T>(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    total: total ?? this.total,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );

  @override
  List<Object?> get props => [
    items,
    page,
    hasMore,
    total,
    isLoadingMore,
    loadMoreFailed,
  ];
}

/// Where a paged list kept inside a bigger state stands (the inbox's
/// notifications, its offers and news): the [PaginatedState] fields
/// without the items.
class PageCursor extends Equatable {
  const PageCursor({
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  /// Everything is in (the sample, a guest).
  static const done = PageCursor();

  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  PageCursor copyWith({
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => PageCursor(
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );

  @override
  List<Object?> get props => [page, hasMore, isLoadingMore, loadMoreFailed];
}

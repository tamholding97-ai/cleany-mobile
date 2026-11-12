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

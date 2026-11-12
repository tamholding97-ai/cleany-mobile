import 'package:equatable/equatable.dart';

/// One page of a paged API list.
class Paged<T> extends Equatable {
  const Paged({
    required this.items,
    required this.total,
    required this.page,
    required this.hasMore,
  });

  final List<T> items;

  /// Across every page (e.g. "12 companies").
  final int total;
  final int page;

  /// The server says there's another page.
  final bool hasMore;

  @override
  List<Object?> get props => [items, total, page, hasMore];
}

int? _int(Object? value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '');

/// Parses a whole reply body, each item with [item]. List shapes read:
///
/// - `{data: {items: [...], total, page, pageSize, pages}}` — the Cleany
///   API's pages (`/companies`, `/bookings`, `/notifications`);
/// - `{data: [...]}` — everything at once: a single page;
/// - `{data: [...], meta: {current_page, last_page, total}}`;
/// - `{data: {data: [...], current_page, last_page, total}}` — Laravel's
///   paginator.
Paged<T> pagedFromJson<T>(
  Map<String, dynamic> body,
  T Function(Map<String, dynamic>) item,
) {
  final data = body['data'];
  if (data is Map<String, dynamic> && data['items'] is List) {
    final items = [
      for (final e in data['items'] as List) item(e as Map<String, dynamic>),
    ];
    final page = _int(data['page']) ?? 1;
    final pages = _int(data['pages']);
    final total = _int(data['total']) ?? items.length;
    final pageSize = _int(data['pageSize']);
    return Paged(
      items: items,
      total: total,
      page: page,
      hasMore: pages != null
          ? page < pages
          : pageSize != null && page * pageSize < total,
    );
  }
  final paginator = data is Map<String, dynamic> ? data : null;
  final raw = paginator != null ? paginator['data'] : data;
  final meta = switch ((body['meta'], paginator?['meta'])) {
    (final Map<String, dynamic> top, _) => top,
    (_, final Map<String, dynamic> inner) => inner,
    _ => paginator ?? const <String, dynamic>{},
  };

  final items = [
    for (final e in raw is List ? raw : const <dynamic>[])
      item(e as Map<String, dynamic>),
  ];
  final page = _int(meta['current_page']) ?? 1;
  return Paged(
    items: items,
    total: _int(meta['total']) ?? items.length,
    page: page,
    hasMore: page < (_int(meta['last_page']) ?? page),
  );
}

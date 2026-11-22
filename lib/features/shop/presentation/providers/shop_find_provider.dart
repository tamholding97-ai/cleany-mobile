import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/storage/local_storage_keys.dart';
import '../../domain/entities/shop_entities.dart';
import '../viewmodels/shop_store.dart';
import 'shop_providers.dart';
import 'shop_search_provider.dart';

/// The Shop search's results for a query, across the shops or in one
/// (`GET /shop/search`). An API without the route: the open shop's
/// loaded catalogue, as the Shop's search always did.
final shopFindProvider = FutureProvider.autoDispose
    .family<ShopSearchResult, ({String q, String? store, String? category})>((
      ref,
      k,
    ) async {
      final q = k.q.trim();
      if (q.length < 2) return ShopSearchResult.empty;
      final r = await ref
          .watch(shopRepositoryProvider)
          .search(q, store: k.store, category: k.category);
      if (r != null) return r.when(success: (x) => x, error: (e) => throw e);
      final data = await ref.watch(shopStoreProvider.future);
      final found = searchShop(q, max: 30, catalog: data.catalog);
      return ShopSearchResult(
        shops: const [],
        products: [
          for (final id in found.products)
            if (data.catalog.productOf(id) case final p?)
              if (k.category == null || p.category == k.category)
                (product: p, store: null),
        ],
      );
    });

/// The member's last searches, newest first, on this device.
class ShopRecentSearches extends AsyncNotifier<List<String>> {
  static const max = 8;

  String get _key =>
      '${SettingsKeys.shopRecent}:${ref.read(shopCustomerIdProvider).value ?? 'guest'}';

  @override
  Future<List<String>> build() async {
    await ref.watch(shopCustomerIdProvider.future);
    final raw = await ref
        .read(hiveServiceProvider)
        .read<List<dynamic>>(SettingsKeys.box, _key);
    return [for (final x in raw ?? const []) '$x'];
  }

  Future<void> add(String q) async {
    final t = q.trim();
    if (t.length < 2) return;
    final next = [
      t,
      for (final x in state.value ?? const <String>[])
        if (x.toLowerCase() != t.toLowerCase()) x,
    ].take(max).toList();
    state = AsyncData(next);
    await _save(next);
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await _save(const []);
  }

  Future<void> _save(List<String> v) async {
    try {
      await ref.read(hiveServiceProvider).write(SettingsKeys.box, _key, v);
    } catch (_) {
      // A search history that can't be kept isn't worth an error.
    }
  }
}

final shopRecentSearchesProvider =
    AsyncNotifierProvider<ShopRecentSearches, List<String>>(
      ShopRecentSearches.new,
    );

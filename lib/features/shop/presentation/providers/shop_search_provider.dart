import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/locale_provider.dart';
import '../../data/shop_catalog.dart';

/// A product or shop category found by the app-wide Search.
class ShopSearchHit extends Equatable {
  const ShopSearchHit({
    required this.isCategory,
    required this.id,
    required this.name,
    this.subtitle,
    this.price,
  });

  final bool isCategory;

  /// A product id, or a category key.
  final String id;

  /// In the member's language.
  final String name;
  final String? subtitle;
  final num? price;

  @override
  List<Object?> get props => [isCategory, id, name, subtitle, price];
}

// `data/search.js`: lower case, no accents or Arabic diacritics, one
// spelling for alef, taa marbuta and yaa, words only.
String shopNorm(String s) {
  var out = s.toLowerCase();
  out = out.replaceAll(RegExp('[̀-ًͯ-ٰٟـ]'), '');
  out = out.replaceAll(RegExp('[أإآٱ]'), 'ا');
  out = out.replaceAll('ة', 'ه').replaceAll('ى', 'ي');
  out = out.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ');
  return out.trim();
}

// Arabic words also match without the article.
List<String> _words(String s) =>
    shopNorm(s)
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w.length > 3 && w.startsWith('ال') ? w.substring(2) : w)
        .toList();

class _Entry {
  const _Entry(this.id, this.name, this.text);

  final String id;
  final List<String> name, text;
}

final _productIndex = shopProducts.map((p) {
  final c = shopCategories.firstWhere((x) => x.key == p.category);
  return _Entry(
    p.id,
    _words('${p.name.en} ${p.name.ar}'),
    _words(
      [
        p.name.en,
        p.name.ar,
        c.name.en,
        c.name.ar,
        shopProductAlso[p.id] ?? '',
        shopCategoryAlso[p.category] ?? '',
      ].join(' '),
    ),
  );
}).toList();

final _categoryIndex = shopCategories
    .map(
      (c) => _Entry(
        c.key,
        _words('${c.name.en} ${c.name.ar}'),
        _words(
          [
            c.name.en,
            c.name.ar,
            c.desc.en,
            c.desc.ar,
            shopCategoryAlso[c.key] ?? '',
          ].join(' '),
        ),
      ),
    )
    .toList();

// How well the query's words fit an entry: every word must start one of
// the entry's words; words in the name count more.
int _score(List<String> qw, _Entry x) {
  var s = 0;
  for (final w in qw) {
    final inName = x.name.any((t) => t.startsWith(w));
    final inText = inName || x.text.any((t) => t.startsWith(w));
    if (!inText) return 0;
    s += inName ? (x.name.contains(w) ? 4 : 3) : 1;
  }
  return s;
}

List<String> _rank(List<String> qw, List<_Entry> list, int max) {
  final hits = <({_Entry x, int s})>[
    for (final x in list)
      if (_score(qw, x) case final s when s > 0) (x: x, s: s),
  ];
  // List.sort isn't stable; the prototype keeps the catalogue's order.
  final order = {for (var i = 0; i < hits.length; i++) hits[i].x.id: i};
  hits.sort((a, b) {
    final c = b.s.compareTo(a.s);
    return c != 0 ? c : order[a.x.id]!.compareTo(order[b.x.id]!);
  });
  return hits.take(max).map((h) => h.x.id).toList();
}

/// `searchShop`: products first, then categories, for the shop's own search.
({List<String> products, List<String> shopCats}) searchShop(
  String q, {
  int max = 18,
}) {
  final qw = _words(q);
  if (qw.isEmpty) return (products: const [], shopCats: const []);
  return (
    products: _rank(qw, _productIndex, max),
    shopCats: _rank(qw, _categoryIndex, max),
  );
}

/// What Search asks the Shop. Lives here so Search doesn't depend on the
/// Shop's repository. Matches English and Arabic whatever the app's
/// language, as `search()` does (`max` 6 per kind).
final shopSearchProvider = FutureProvider.family<List<ShopSearchHit>, String>((
  ref,
  query,
) async {
  final code =
      ref.watch(localeProvider)?.languageCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final ar = code == 'ar';
  final r = searchShop(query, max: 6);
  return [
    for (final id in r.products)
      () {
        final p = shopProducts.firstWhere((x) => x.id == id);
        return ShopSearchHit(
          isCategory: false,
          id: p.id,
          name: ar ? p.name.ar : p.name.en,
          subtitle: ar ? p.size.ar : p.size.en,
          price: p.price,
        );
      }(),
    for (final k in r.shopCats)
      () {
        final c = shopCategories.firstWhere((x) => x.key == k);
        return ShopSearchHit(
          isCategory: true,
          id: c.key,
          name: ar ? c.name.ar : c.name.en,
          subtitle: ar ? c.desc.ar : c.desc.en,
        );
      }(),
  ];
});

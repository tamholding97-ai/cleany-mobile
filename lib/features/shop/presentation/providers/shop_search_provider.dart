import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/locale_provider.dart';
import '../../data/sample/sample_shop_catalog.dart';
import '../../domain/entities/shop_entities.dart';
import 'shop_providers.dart';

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

typedef _Index = ({List<_Entry> products, List<_Entry> categories});

_Index _build({
  required Iterable<({String id, String cat, String name, String also})> ps,
  required Iterable<({String key, String name, String desc})> cs,
  // The sample's own search words; the API's index has only its names.
  Map<String, String> catAlso = const {},
}) {
  final catNames = {for (final c in cs) c.key: c.name};
  return (
    products: [
      for (final p in ps)
        _Entry(
          p.id,
          _words(p.name),
          _words(
            [
              p.name,
              catNames[p.cat] ?? '',
              p.also,
              catAlso[p.cat] ?? '',
            ].join(' '),
          ),
        ),
    ],
    categories: [
      for (final c in cs)
        _Entry(
          c.key,
          _words(c.name),
          _words([c.name, c.desc, catAlso[c.key] ?? ''].join(' ')),
        ),
    ],
  );
}

final _sampleIndex = _build(
  catAlso: shopCategoryAlso,
  ps: [
    for (final p in shopProducts)
      (
        id: p.id,
        cat: p.category,
        name: '${p.name.en} ${p.name.ar}',
        also: shopProductAlso[p.id] ?? '',
      ),
  ],
  cs: [
    for (final c in shopCategories)
      (
        key: c.key,
        name: '${c.name.en} ${c.name.ar}',
        desc: '${c.desc.en} ${c.desc.ar}',
      ),
  ],
);

final _indexes = Expando<_Index>();

/// A loaded catalogue's index (the API's, in the app's language).
_Index _indexOf(ShopCatalog c) => _indexes[c] ??= _build(
  ps: [
    for (final p in c.products)
      (id: p.id, cat: p.category, name: '${p.name.en} ${p.name.ar}', also: ''),
  ],
  cs: [
    for (final x in c.categories)
      (
        key: x.key,
        name: '${x.name.en} ${x.name.ar}',
        desc: '${x.desc.en} ${x.desc.ar}',
      ),
  ],
);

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
/// In [catalog] (the loaded one), or the sample's when there's none.
({List<String> products, List<String> shopCats}) searchShop(
  String q, {
  int max = 18,
  ShopCatalog? catalog,
}) {
  final qw = _words(q);
  if (qw.isEmpty) return (products: const [], shopCats: const []);
  final index = catalog == null ? _sampleIndex : _indexOf(catalog);
  return (
    products: _rank(qw, index.products, max),
    shopCats: _rank(qw, index.categories, max),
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
  if (ref.watch(useApiProvider)) {
    // The API's catalogue (`GET /shop`), in the app's language.
    final c = await ref.watch(shopCatalogProvider.future);
    final r = searchShop(query, max: 6, catalog: c);
    return [
      for (final id in r.products)
        if (c.productOf(id) case final p?)
          ShopSearchHit(
            isCategory: false,
            id: p.id,
            name: p.name.en,
            subtitle: p.size.en,
            price: p.price,
          ),
      for (final k in r.shopCats)
        if (c.categoryOf(k) case final x?)
          ShopSearchHit(
            isCategory: true,
            id: x.key,
            name: x.name.en,
            subtitle: x.desc.en,
          ),
    ];
  }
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

import '../entities/catalog.dart';
import '../entities/search_results.dart';

const _latin = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
};
final _marks = RegExp('[̀-ًͯ-ٰٟـ]');
final _alef = RegExp('[أإآٱ]');
final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// `norm`: lower case, no accents or Arabic diacritics, one spelling for
/// alef, taa marbuta and yaa, words only. `NFKD` isn't in Dart's core, so
/// the composed letters it would split are mapped here.
String normalizeSearchText(String? s) {
  final lower = (s ?? '').toLowerCase();
  final b = StringBuffer();
  for (final r in lower.runes) {
    final c = String.fromCharCode(r);
    b.write(_latin[c] ?? c);
  }
  return b
      .toString()
      .replaceAll(_marks, '')
      .replaceAll(_alef, 'ا')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(_nonWord, ' ')
      .trim();
}

/// `words`: Arabic words also match without the article ("المكيف", "مكيف").
List<String> searchWords(String? s) => [
  for (final w in normalizeSearchText(s).split(' '))
    if (w.isNotEmpty) w.length > 3 && w.startsWith('ال') ? w.substring(2) : w,
];

class _Entry<T> {
  _Entry(this.item, this.name, this.text);

  final T item;
  final List<String> name, text;
}

/// Extra words people type that the names don't contain (`ALSO`).
const _also = {
  'ac_maintenance': 'aircon air conditioner conditioning cooling تكييف مكيف',
  'plumbing': 'plumber pipe leak tap toilet drain سباك سباكه تسريب',
  'electrical_maintenance': 'electrician power light socket كهربائي كهرباء',
  'pest_control':
      'pest insects cockroach termite rat mosquito حشرات صراصير فئران رش',
  'deep_cleaning': 'deep sofa carpet mattress upholstery كنب سجاد مراتب عميق',
  'residential_cleaning': 'home house maid apartment villa منزل بيت شقه فيلا',
  'office_cleaning': 'office workplace مكتب مكاتب',
  'commercial_cleaning':
      'shop restaurant building facade glass محل مطعم مبنى واجهات زجاج',
  'facility_management': 'facility fm contract maintenance مرافق عقد',
  'general_repairs':
      'repair handyman carpentry paint door tile اصلاح نجاره دهان باب بلاط',
  'other_services':
      'car wash babysitting hospitality غسيل سيارات رعايه اطفال ضيافه',
};

/// `search()`: pure, so the rules are tested without the UI. Matches in
/// English and Arabic whatever the app's language.
class CatalogSearch {
  CatalogSearch(this.catalog) {
    final cleany = catalog.coTypes('cleany').toSet();
    final partners = catalog.partners;
    for (final c in catalog.kitCategories) {
      final also = _also[c.k] ?? '';
      _cats.add(
        _Entry(
          c.k,
          searchWords('${c.name.en} ${c.name.ar}'),
          searchWords(
            [
              c.name.en,
              c.name.ar,
              c.desc.en,
              c.desc.ar,
              also,
              for (final t in c.types) '${t.name.en} ${t.name.ar}',
            ].join(' '),
          ),
        ),
      );
      for (final x in c.types) {
        _types.add(
          _Entry(
            SearchService(
              k: x.k,
              category: c.k,
              cleany: cleany.contains(x.k),
              partners: [
                for (final p in partners)
                  if (catalog.coTypes(p.id).contains(x.k)) p.id,
              ],
            ),
            searchWords('${x.name.en} ${x.name.ar}'),
            searchWords(
              [x.name.en, x.name.ar, c.name.en, c.name.ar, also].join(' '),
            ),
          ),
        );
      }
    }
    for (final p in partners) {
      _companies.add(
        _Entry(
          p.id,
          searchWords('${p.name.en} ${p.name.ar}'),
          searchWords(
            [
              p.name.en,
              p.name.ar,
              p.tagline.en,
              p.tagline.ar,
              for (final k in catalog.coTypes(p.id)) _typeText(k),
            ].join(' '),
          ),
        ),
      );
    }
  }

  final Catalog catalog;
  final _cats = <_Entry<String>>[];
  final _types = <_Entry<SearchService>>[];
  final _companies = <_Entry<String>>[];

  String _typeText(String k) {
    final x = catalog.typeOf(k);
    if (x == null) return '';
    return '${x.type.name.en} ${x.type.name.ar} ${_also[x.cat.k] ?? ''}';
  }

  /// Every word must start one of the entry's words; words in the name
  /// count more than words in the description.
  static int _score(List<String> query, _Entry<dynamic> x) {
    var s = 0;
    for (final w in query) {
      final inName = x.name.any((t) => t.startsWith(w));
      final inText = inName || x.text.any((t) => t.startsWith(w));
      if (!inText) return 0;
      s += inName ? (x.name.contains(w) ? 4 : 3) : 1;
    }
    return s;
  }

  List<T> _rank<T>(List<String> query, List<_Entry<T>> list, int max) {
    final scored = <(_Entry<T>, int)>[
      for (final x in list)
        if (_score(query, x) case final s when s > 0) (x, s),
    ];
    // `sort` is stable in JS; `mergeSort` semantics via the index tiebreak.
    final indexed = scored.indexed.toList()
      ..sort((a, b) {
        final byScore = b.$2.$2.compareTo(a.$2.$2);
        return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
      });
    return [for (final e in indexed.take(max)) e.$2.$1.item];
  }

  SearchResults search(String q, {int max = 6}) {
    final query = searchWords(q);
    if (query.isEmpty) return const SearchResults();
    final shown = catalog.listing.map((l) => l.id).toSet();
    final types = [
      for (final e in _types)
        _Entry(
          SearchService(
            k: e.item.k,
            category: e.item.category,
            cleany: e.item.cleany,
            partners: e.item.partners.where(shown.contains).toList(),
          ),
          e.name,
          e.text,
        ),
    ].where((e) => e.item.cleany || e.item.partners.isNotEmpty).toList();
    return SearchResults(
      services: _rank(query, types, max),
      categories: _rank(query, _cats, max),
      companies: _rank(
        query,
        _companies.where((e) => shown.contains(e.item)).toList(),
        max,
      ),
    );
  }
}

/// Suggested searches when the box is empty (`POPULAR`).
const popularSearches = [
  ('Deep cleaning', 'تنظيف عميق'),
  ('AC not cooling', 'المكيف لا يبرد'),
  ('Move-out cleaning', 'تنظيف الانتقال'),
  ('Water leak', 'تسريب مياه'),
  ('Sofa cleaning', 'تنظيف الكنب'),
  ('Pest control', 'مكافحة الحشرات'),
  ('Office cleaning', 'تنظيف المكاتب'),
  ('Painting', 'دهان'),
];

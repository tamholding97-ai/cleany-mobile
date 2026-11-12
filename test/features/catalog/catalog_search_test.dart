import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/services/catalog_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = CatalogSearch(buildSampleCatalog());

  group('normalizeSearchText', () {
    test('lowers case and strips accents', () {
      expect(normalizeSearchText('Café  CLEANING!'), 'cafe cleaning');
    });

    test('unifies Arabic spellings and removes marks', () {
      expect(normalizeSearchText('الْمَكِيّف'), 'المكيف');
      expect(normalizeSearchText('أحمد إبراهيم آية'), 'احمد ابراهيم ايه');
      expect(normalizeSearchText('صيانة'), 'صيانه');
      expect(normalizeSearchText('مبنى'), 'مبني');
      expect(normalizeSearchText('مسؤول مئة'), 'مسوول ميه');
    });
  });

  test('Arabic words also match without the article', () {
    expect(searchWords('المكيف والسباكة'), ['مكيف', 'والسباكه']);
    expect(searchWords('ال'), ['ال']);
  });

  group('search', () {
    test('an empty or punctuation-only query finds nothing', () {
      expect(engine.search('').total, 0);
      expect(engine.search('  !! ').total, 0);
    });

    test('finds services, categories and companies in English', () {
      final r = engine.search('ac');
      expect(r.categories, contains('ac_maintenance'));
      expect(r.services.map((s) => s.k), contains('ac_service'));
      expect(r.companies, contains('breeze'));
    });

    test('finds the same in Arabic whatever the spelling', () {
      for (final q in ['مكيف', 'المكيف', 'تكييف']) {
        expect(
          engine.search(q).categories,
          contains('ac_maintenance'),
          reason: q,
        );
      }
    });

    test('matches extra words and word starts', () {
      expect(engine.search('sofa').categories, contains('deep_cleaning'));
      expect(engine.search('plumb').categories, contains('plumbing'));
      expect(engine.search('كنب').categories, contains('deep_cleaning'));
    });

    test('every word must match', () {
      expect(engine.search('sofa zzzz').total, 0);
    });

    test('words in the name rank above words in the description', () {
      expect(engine.search('deep').categories.first, 'deep_cleaning');
    });

    test('caps each group and keeps partner-only types', () {
      final r = engine.search('cleaning', max: 3);
      expect(r.services.length, lessThanOrEqualTo(3));
      final land = engine.search('landscaping').services.first;
      expect(land.k, 'ot_landscaping');
      expect(land.cleany, isFalse);
      expect(land.partners, contains('rawdah'));
    });
  });
}

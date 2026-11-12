import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog_entities.dart';
import 'package:cleany/features/catalog/domain/services/company_ranking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = buildSampleCatalog();

  group('companyRankScore (engine.rankScore)', () {
    test('matches the prototype formula', () {
      const s = CompanyStats(rating: 4.8, reviews: 642, jobs: 2300);
      // The same inputs through `engine.js` give 93.54.
      expect(companyRankScore(s), 93.54);
    });

    test('a few five-star reviews do not outrank hundreds', () {
      const few = CompanyStats(rating: 5, reviews: 3, jobs: 5);
      const many = CompanyStats(rating: 4.6, reviews: 400, jobs: 2000);
      expect(companyRankScore(many), greaterThan(companyRankScore(few)));
    });

    test('reviews and jobs saturate at 1,000 and 10,000', () {
      const a = CompanyStats(rating: 4.5, reviews: 999999, jobs: 9999999);
      const b = CompanyStats(rating: 4.5, reviews: 1000000, jobs: 10000000);
      expect(companyRankScore(a), closeTo(companyRankScore(b), 0.02));
    });
  });

  group('topCompanies', () {
    test('ranks partners only, numbered from 1, at most n', () {
      final top = topCompanies(catalog.partners, catalog.statsOf, n: 5);
      expect(top.length, 5);
      expect(top.map((r) => r.rank), [1, 2, 3, 4, 5]);
      expect(top.any((r) => r.company.id == 'cleany'), isFalse);
      expect([
        for (var i = 1; i < top.length; i++) top[i - 1].score >= top[i].score,
      ], everyElement(isTrue));
    });

    test('breaks a tied score on rating, then reviews, then jobs', () {
      Company co(String id) => Company(
        id: id,
        mark: 'sun',
        color: 0,
        color2: 0,
        name: catalog.cleany.name,
        tagline: catalog.cleany.name,
        about: catalog.cleany.name,
        rating: 4,
        reviews: 1,
        jobs: 1,
        since: 2020,
        response: 1,
        languages: catalog.cleany.name,
        badges: const [],
        services: const {},
        quotes: const [],
      );
      const same = CompanyStats(rating: 4.7, reviews: 100, jobs: 500);
      final top = topCompanies([co('a'), co('b')], (_) => same);
      expect(top.map((r) => r.company.id), ['a', 'b']);
    });
  });

  test('market order: packages, then the longest partners first', () {
    expect(catalog.shownPartners.map((p) => p.id), [
      'lumen',
      'saqr',
      'sahab',
      'breeze',
      'haris',
      'sidra',
      'najma',
      'bareeq',
      'majlis',
      'rawdah',
      'wadi',
    ]);
    expect(catalog.partners.length, 11);
  });
}

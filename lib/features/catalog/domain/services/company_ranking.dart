import 'dart:math' as math;

import '../entities/catalog_entities.dart';

double _log10(num x) => math.log(x) / math.ln10;

/// `rankScore`: the Top 10 ranking. The rating is pulled towards a typical
/// 4.5 when there are few reviews, so a handful of five-star reviews can't
/// outrank hundreds. Nothing else counts: there is no paid placement.
double companyRankScore(CompanyStats s) {
  const priorReviews = 50, priorRating = 4.5, wRating = 70, wReviews = 15;
  const wJobs = 15;
  final adj =
      (s.reviews * s.rating + priorReviews * priorRating) /
      (s.reviews + priorReviews);
  final r = math.min(1.0, _log10(s.reviews + 1) / 3); // 1 at 1,000 reviews
  final j = math.min(1.0, _log10(s.jobs + 1) / 4); // 1 at 10,000 jobs
  return (((wRating * (adj / 5) + wReviews * r + wJobs * j) * 100).round()) /
      100;
}

class RankedCompany {
  const RankedCompany(this.company, this.score, this.rank);

  final Company company;
  final double score;
  final int rank;
}

/// `companies.top(n)`: tie-breaks on rating, reviews, then jobs.
List<RankedCompany> topCompanies(
  List<Company> partners,
  CompanyStats Function(String id) statsOf, {
  int n = 10,
}) {
  final rows = [
    for (final p in partners)
      (p: p, s: statsOf(p.id), score: companyRankScore(statsOf(p.id))),
  ];
  rows.sort((a, b) {
    if (b.score != a.score) return b.score.compareTo(a.score);
    if (b.s.rating != a.s.rating) return b.s.rating.compareTo(a.s.rating);
    if (b.s.reviews != a.s.reviews) return b.s.reviews.compareTo(a.s.reviews);
    return b.s.jobs.compareTo(a.s.jobs);
  });
  return [
    for (final (i, r) in rows.take(n).indexed)
      RankedCompany(r.p, r.score, i + 1),
  ];
}

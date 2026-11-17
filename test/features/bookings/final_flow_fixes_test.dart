import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/features/bookings/presentation/pages/booking_detail_page.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Final flow (17 Nov): the rating heading's names, the review's tags.
void main() {
  test('names: "Grace and Maria", "Grace, Maria and Joy" (EN and AR)', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(joinNames(en, ['Grace']), 'Grace');
    expect(joinNames(en, ['Grace', 'Maria']), 'Grace and Maria');
    expect(joinNames(en, ['Grace', 'Maria', 'Joy']), 'Grace, Maria and Joy');
    expect(
      en.howDid(joinNames(en, ['Grace', 'Maria'])),
      'How did Grace and Maria do?',
    );
    expect(joinNames(ar, ['غريس', 'ماريا']), 'غريس وماريا');
    expect(joinNames(ar, ['غريس', 'ماريا', 'جوي']), 'غريس، ماريا وجوي');
  });

  test('the review card names its tags as values.reviewTags does', () {
    const known = [
      ReviewTag('punctual', Bilingual('On time', 'في الموعد')),
      ReviewTag('thorough', Bilingual('Thorough', 'دقيق')),
    ];
    expect(
      reviewTagNames(['punctual', 'thorough', 'gone'], known, const Fmt('en')),
      ['On time', 'Thorough'],
    );
    expect(reviewTagNames(['punctual'], known, const Fmt('ar')), ['في الموعد']);
  });
}

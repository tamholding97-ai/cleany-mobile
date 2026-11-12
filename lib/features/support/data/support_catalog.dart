import '../../../core/utils/i18n.dart';

/// `CONFIG.support`.
abstract final class SupportConfig {
  static const phone = '+974 3133 3973';
  static const email = 'info@cleany.qa';
  static const address = Bilingual(
    'Marina Twins Tower A, Floor 23, No. 234, Lusail, Doha, Qatar',
    'برج مارينا توينز A، الطابق 23، رقم 234، لوسيل، الدوحة، قطر',
  );

  /// `telHref`.
  static String telHref(String v) =>
      'tel:${v.replaceAll(RegExp(r'[^\d+]'), '')}';
}

/// `TICKET_TYPES`. The prototype swaps `sparkle` for `broom` on the tiles,
/// so the icon here is already the one shown.
class TicketType {
  const TicketType(this.id, this.icon, this.name);

  final String id, icon;
  final Bilingual name;
}

const ticketTypes = <TicketType>[
  TicketType(
    'quality',
    'broom',
    Bilingual('Quality of cleaning', 'جودة التنظيف'),
  ),
  TicketType('late', 'clock', Bilingual('Late arrival', 'التأخر في الوصول')),
  TicketType('damage', 'warning', Bilingual('Damage or loss', 'ضرر أو فقدان')),
  TicketType(
    'billing',
    'card',
    Bilingual('Billing or payment', 'الفواتير أو الدفع'),
  ),
  TicketType('conduct', 'users', Bilingual('Team conduct', 'سلوك الفريق')),
  TicketType('other', 'chat', Bilingual('Something else', 'أمر آخر')),
];

Bilingual? ticketTypeName(String id) {
  for (final x in ticketTypes) {
    if (x.id == id) return x.name;
  }
  return null;
}

/// `REVIEW_TAGS`.
class ReviewTag {
  const ReviewTag(this.id, this.name);

  final String id;
  final Bilingual name;
}

const reviewTagsGood = <ReviewTag>[
  ReviewTag('punctual', Bilingual('On time', 'في الموعد')),
  ReviewTag('thorough', Bilingual('Thorough', 'عمل دقيق')),
  ReviewTag('friendly', Bilingual('Friendly', 'تعامل لطيف')),
  ReviewTag('respectful', Bilingual('Respectful of my home', 'احترام للمنزل')),
  ReviewTag('value', Bilingual('Great value', 'قيمة ممتازة')),
];

const reviewTagsBad = <ReviewTag>[
  ReviewTag('missed', Bilingual('Missed spots', 'أماكن لم تُنظَّف')),
  ReviewTag('late', Bilingual('Arrived late', 'تأخر في الوصول')),
  ReviewTag('rushed', Bilingual('Felt rushed', 'عمل مستعجل')),
  ReviewTag('comms', Bilingual('Communication', 'التواصل')),
];

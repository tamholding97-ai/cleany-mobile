// The prototype's support data (`CONFIG.support`, `TICKET_TYPES`,
// `REVIEW_TAGS`): sample mode and the tests only.
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/support_entities.dart';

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

/// `TICKET_TYPES`.
const sampleTicketTypes = <SupportRequestType>[
  SupportRequestType(
    key: 'quality',
    icon: 'broom',
    name: Bilingual('Quality of cleaning', 'جودة التنظيف'),
    aboutBooking: true,
  ),
  SupportRequestType(
    key: 'late',
    icon: 'clock',
    name: Bilingual('Late arrival', 'التأخر في الوصول'),
    aboutBooking: true,
  ),
  SupportRequestType(
    key: 'damage',
    icon: 'warning',
    name: Bilingual('Damage or loss', 'ضرر أو فقدان'),
    aboutBooking: true,
  ),
  SupportRequestType(
    key: 'billing',
    icon: 'card',
    name: Bilingual('Billing or payment', 'الفواتير أو الدفع'),
    aboutBooking: true,
  ),
  SupportRequestType(
    key: 'conduct',
    icon: 'users',
    name: Bilingual('Team conduct', 'سلوك الفريق'),
    aboutBooking: true,
  ),
  SupportRequestType(
    key: 'other',
    icon: 'chat',
    name: Bilingual('Something else', 'أمر آخر'),
  ),
];

const sampleReviewTags = <ReviewTag>[
  ReviewTag('punctual', Bilingual('On time', 'في الموعد')),
  ReviewTag('thorough', Bilingual('Thorough', 'عمل دقيق')),
  ReviewTag('friendly', Bilingual('Friendly', 'تعامل لطيف')),
  ReviewTag('respectful', Bilingual('Respectful of my home', 'احترام للمنزل')),
  ReviewTag('value', Bilingual('Great value', 'قيمة ممتازة')),

  ReviewTag(
    'missed',
    Bilingual('Missed spots', 'أماكن لم تُنظَّف'),
    positive: false,
  ),
  ReviewTag(
    'late',
    Bilingual('Arrived late', 'تأخر في الوصول'),
    positive: false,
  ),
  ReviewTag('rushed', Bilingual('Felt rushed', 'عمل مستعجل'), positive: false),
  ReviewTag('comms', Bilingual('Communication', 'التواصل'), positive: false),
];

/// The sample's limits (the prototype's form).
const sampleSupportLimits = SupportLimits(
  descriptionMin: 10,
  descriptionMax: 400,
  replyMax: 400,
  feedbackMin: 10,
  feedbackMax: 1000,
  photos: 4,
  replyPhotos: 4,
);

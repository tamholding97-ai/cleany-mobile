import '../../../../core/utils/i18n.dart';

/// One step of `ticket.history`.
class TicketStep {
  const TicketStep({required this.status, required this.at, this.note});

  final String status;
  final DateTime at;
  final String? note;
}

/// One message of a request's conversation with Cleany (the API's).
class TicketMessage {
  const TicketMessage({
    required this.fromCleany,
    required this.body,
    required this.at,
  });

  final bool fromCleany;
  final String body;
  final DateTime at;
}

/// The prototype's support ticket.
class Ticket {
  const Ticket({
    required this.id,
    required this.ref,
    this.bookingId,
    this.shopOrderId,
    this.shopOrderRef,
    required this.type,
    required this.description,
    this.photos = const [],
    this.contactPhone,
    required this.status,
    required this.createdAt,
    required this.history,
    this.messages = const [],
    this.hasReply = false,
  });

  final String id, ref, type, description, status;
  final String? bookingId, contactPhone;

  /// The Cleany Mart order it's about (`shopOrder {id, ref}`).
  final String? shopOrderId, shopOrderRef;
  final List<String> photos;
  final DateTime createdAt;
  final List<TicketStep> history;

  /// The conversation with Cleany, oldest first (the API's requests).
  final List<TicketMessage> messages;

  /// Cleany replied since the customer last wrote.
  final bool hasReply;

  bool get isOpen => status != 'resolved';

  TicketStep? stepOf(String s) {
    for (final h in history) {
      if (h.status == s) return h;
    }
    return null;
  }

  /// The history step carrying the resolution note, if any.
  TicketStep? get resolution {
    for (final h in history) {
      if (h.note != null && h.status == 'resolved') return h;
    }
    return null;
  }

  Ticket copyWith({String? status, List<TicketStep>? history}) => Ticket(
    id: id,
    ref: ref,
    bookingId: bookingId,
    shopOrderId: shopOrderId,
    shopOrderRef: shopOrderRef,
    type: type,
    description: description,
    photos: photos,
    contactPhone: contactPhone,
    status: status ?? this.status,
    createdAt: createdAt,
    history: history ?? this.history,
    messages: messages,
    hasReply: hasReply,
  );
}

/// One question of Help & Support (`GET /support` `faqs`).
class HelpFaq {
  const HelpFaq({
    required this.id,
    required this.question,
    required this.answer,
    this.category,
  });

  final String id, question, answer;

  /// One of [HelpContent.faqCategories]' keys.
  final String? category;
}

/// The Contact Support screen as the dashboard sets it (`contact`). A
/// null value isn't offered: its button is hidden.
class HelpContact {
  const HelpContact({
    this.title = '',
    this.text = '',
    this.email = '',
    this.tips = const [],
    this.phone,
    this.whatsapp,
    this.address,
    this.hours,
  });

  final String title, text, email;

  /// "For a faster reply".
  final List<String> tips;
  final String? phone, whatsapp, address, hours;
}

/// A kind of support request (`requestTypes`): `aboutBooking` offers to
/// choose the booking.
class SupportRequestType {
  const SupportRequestType({
    required this.key,
    required this.icon,
    required this.name,
    this.aboutBooking = false,
    this.aboutShopOrder = false,
  });

  final String key, icon;
  final Bilingual name;
  final bool aboutBooking;

  /// About a Cleany Mart order (`aboutShopOrder`): the order is needed.
  final bool aboutShopOrder;
}

/// `GET /support` `limits`; null: the server didn't say.
class SupportLimits {
  const SupportLimits({
    this.descriptionMin,
    this.descriptionMax,
    this.replyMax,
    this.feedbackMin,
    this.feedbackMax,
    this.photos,
    this.replyPhotos,
    this.photoMb,
  });

  final int? descriptionMin, descriptionMax, replyMax;
  final int? feedbackMin, feedbackMax, photos, replyPhotos, photoMb;
}

/// A group of questions on Help & Support.
class FaqCategory {
  const FaqCategory(this.category, this.items);
  final Bilingual category;
  final List<FaqItem> items;
}

class FaqItem {
  const FaqItem(this.question, this.answer);
  final Bilingual question, answer;
}

/// A tag on a visit's review (`/app/config` `values.reviewTags`).
class ReviewTag {
  const ReviewTag(this.id, this.name, {this.positive = true});

  final String id;
  final Bilingual name;
  final bool positive;
}

/// Everything on Help & Support, in the app's language.
class HelpContent {
  const HelpContent({
    this.faqs = const [],
    this.faqCategories = const [],
    this.contact,
    this.requestTypes = const [],
    this.limits = const SupportLimits(),
  });

  final List<HelpFaq> faqs;

  /// `{key, name}` of the FAQ's tabs, in order.
  final List<({String key, String name})> faqCategories;
  final HelpContact? contact;
  final List<SupportRequestType> requestTypes;
  final SupportLimits limits;
}

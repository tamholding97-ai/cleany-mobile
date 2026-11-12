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
  });

  final String id, question, answer;
}

/// The Contact Support screen as the dashboard sets it (`contact`).
class HelpContact {
  const HelpContact({
    this.title = '',
    this.text = '',
    this.email = '',
    this.tips = const [],
  });

  final String title, text, email;

  /// "For a faster reply".
  final List<String> tips;
}

/// Everything on Help & Support, in the app's language.
class HelpContent {
  const HelpContent({this.faqs = const [], this.contact});

  final List<HelpFaq> faqs;
  final HelpContact? contact;
}

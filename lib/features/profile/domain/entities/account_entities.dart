import '../../../../core/utils/i18n.dart';

/// `user.prefs`.
class AccountPrefs {
  const AccountPrefs({
    this.reminders = true,
    this.offers = true,
    this.push = true,
    this.sms = true,
    this.email = false,
  });

  final bool reminders, offers, push, sms, email;

  AccountPrefs copyWith({
    bool? reminders,
    bool? offers,
    bool? push,
    bool? sms,
    bool? email,
  }) => AccountPrefs(
    reminders: reminders ?? this.reminders,
    offers: offers ?? this.offers,
    push: push ?? this.push,
    sms: sms ?? this.sms,
    email: email ?? this.email,
  );
}

/// `user.devices[]`.
class AccountDevice {
  const AccountDevice({
    required this.id,
    required this.name,
    required this.city,
    required this.current,
    this.appVersion,
    this.lastSeenAt,
  });

  /// [city] is the sample's; the API has none (it's left empty).
  final String id, name, city;
  final bool current;

  /// From the API's `GET /devices`.
  final String? appVersion;
  final DateTime? lastSeenAt;
}

/// One switch of the API's notification settings
/// (`GET /notifications/settings`): which types the member may turn off,
/// worded by the server in the app's language.
class NotificationSwitch {
  const NotificationSwitch({
    required this.key,
    required this.title,
    this.description = '',
    required this.enabled,
    this.locked = false,
  });

  final String key, title, description;
  final bool enabled;

  /// Always on (`locked`: bookings, Shop orders, support, account).
  final bool locked;

  NotificationSwitch copyWith({bool? enabled}) => NotificationSwitch(
    key: key,
    title: title,
    description: description,
    enabled: enabled ?? this.enabled,
    locked: locked,
  );
}

/// A code went to a new email or mobile (`POST /profile/email|phone`).
class ContactCodeSent {
  const ContactCodeSent({
    required this.destination,
    this.resendAfterSeconds = 60,
    this.sent = true,
  });

  /// False when asked again too soon: nothing went, wait
  /// [resendAfterSeconds] (`POST /profile/email/resend`'s `emailSent`).
  final bool sent;

  /// Masked, for "code sent to …".
  final String destination;
  final int resendAfterSeconds;
}

/// What the account screens need beyond `UserEntity`.
class AccountData {
  const AccountData({
    this.prefs = const AccountPrefs(),
    this.devices = const [],
    this.deletionRequestedAt,
    this.switches,
  });

  final AccountPrefs prefs;
  final List<AccountDevice> devices;

  /// The API's notification switches; null with the sample, whose
  /// [prefs] are the prototype's fixed ones.
  final List<NotificationSwitch>? switches;
  final DateTime? deletionRequestedAt;

  /// When a requested deletion completes: 30 days after the request.
  DateTime? get deletionDueAt =>
      deletionRequestedAt?.add(const Duration(days: 30));

  AccountData copyWith({
    AccountPrefs? prefs,
    List<AccountDevice>? devices,
    DateTime? Function()? deletionRequestedAt,
    List<NotificationSwitch>? switches,
  }) => AccountData(
    prefs: prefs ?? this.prefs,
    devices: devices ?? this.devices,
    switches: switches ?? this.switches,
    deletionRequestedAt: deletionRequestedAt == null
        ? this.deletionRequestedAt
        : deletionRequestedAt(),
  );
}

/// One saved address as `/profile/addresses` shows it.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.kind,
    this.label = '',
    required this.propertyType,
    required this.area,
    required this.zone,
    required this.street,
    required this.building,
    this.buildingName = '',
    this.unit = '',
    this.isDefault = false,
    this.accessNotes = '',
  });

  final String id, kind, label, propertyType, zone, street, building;
  final String buildingName, unit;

  /// The address's standing access notes.
  final String accessNotes;
  final Bilingual area;
  final bool isDefault;
}

/// A team member named on a booking.
class AccountTeamMember {
  const AccountTeamMember({
    required this.id,
    required this.name,
    required this.short,
    required this.tone,
  });

  final String id;
  final Bilingual name, short;

  /// ARGB, so the domain stays free of Flutter's `Color`.
  final int tone;
}

/// The little of a booking that requests, ratings, payments and
/// notifications show. Display names are already worked out by the source.
class AccountBooking {
  const AccountBooking({
    required this.id,
    required this.ref,
    required this.providerId,
    required this.status,
    required this.start,
    required this.lines,
    required this.area,
    this.img,
    this.pos,
    this.icon = 'broom',
    this.tint,
    this.team = const [],
    this.family = 'cleaning',
    this.isQuote = false,
    this.window,
    this.reviewed = false,
  });

  final String id, ref, providerId, status, icon, family;
  final DateTime start;

  /// One name per service in the visit.
  final List<Bilingual> lines;
  final Bilingual area;
  final String? img, pos;
  final int? tint;
  final List<AccountTeamMember> team;
  final bool isQuote;

  /// The time of day until the arrival time is confirmed, or null once set.
  final Bilingual? window;
  final bool reviewed;

  AccountBooking copyWith({bool? reviewed}) => AccountBooking(
    id: id,
    ref: ref,
    providerId: providerId,
    status: status,
    start: start,
    lines: lines,
    area: area,
    img: img,
    pos: pos,
    icon: icon,
    tint: tint,
    team: team,
    family: family,
    isQuote: isQuote,
    window: window,
    reviewed: reviewed ?? this.reviewed,
  );
}

/// One row on Payments and receipts.
class AccountPayment {
  const AccountPayment({
    required this.id,
    required this.bookingId,
    required this.method,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.collectedAt,
    this.paidVia,
    this.receiptNo,
    this.shopOrderId,
    this.ref,
  });

  final String id, bookingId, method, status;

  /// A Cleany Shop order's payment, with the order's reference.
  final String? shopOrderId, ref;
  final num amount;
  final DateTime createdAt;
  final DateTime? paidAt, collectedAt;
  final String? paidVia, receiptNo;
}

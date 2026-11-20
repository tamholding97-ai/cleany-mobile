import '../../../../core/utils/i18n.dart';
import '../kit/booking_kit.dart';

/// All times here are epoch milliseconds, as the rules work on them.
DateTime msToDate(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

/// `L(x)` for a server-side field that isn't typed `Bilingual` in the kit.
class TeamMember {
  const TeamMember({
    required this.id,
    required this.providerId,
    required this.name,
    required this.short,
    required this.shift,
    this.fri,
    required this.tone,
    this.skills,
    this.jobTitle,
  });

  final String id, providerId;
  final Bilingual name, short;
  final List<String> shift;
  final List<String>? fri;
  final int tone;

  /// Technicians' skills; null means the company's hourly services.
  final List<String>? skills;

  /// The API's `team[].jobTitle` ("Technician"), in the app's language.
  final String? jobTitle;
}

class BookingLine {
  const BookingLine({
    required this.serviceId,
    required this.hours,
    this.kitType,
    this.name,
  });

  final String serviceId;
  final String? kitType;
  final double hours;

  /// The API's own name for the service (`nameEn` / `nameAr`), when it
  /// sends one.
  final Bilingual? name;
}

class PriceLine {
  const PriceLine({
    this.serviceId,
    this.kitType,
    this.hours,
    this.rate,
    this.billable,
    required this.subtotal,
    this.amountSent = true,
  });

  final String? serviceId, kitType;
  final double? hours;
  final num? rate;
  final double? billable;
  final double subtotal;

  /// False when the API sent the line without an `amount` (a quotation's
  /// service): no amount is shown for it, never a made-up 0.
  final bool amountSent;
}

class PriceDiscount {
  const PriceDiscount({
    required this.kind,
    required this.pct,
    required this.amount,
    this.providerId,
  });

  /// `first`, `morning` or `provider`.
  final String kind;
  final int pct;
  final double amount;
  final String? providerId;
}

class BookingPrice {
  const BookingPrice({
    required this.providerId,
    required this.kind,
    required this.lines,
    this.rate,
    required this.hours,
    required this.cleaners,
    this.billable,
    required this.subtotal,
    this.suppliesRate = 0,
    this.supplies = 0,
    this.discount,
    this.tax = 0,
    required this.total,
    this.maxCleaners,
  });

  final String providerId;

  /// The biggest team this company sends for the visit (`POST /estimate`
  /// `maxWorkers`); null when the server didn't say.
  final int? maxCleaners;

  /// `estimate`, `quote`, or `hourly` for a visit booked before the form.
  final String kind;
  final List<PriceLine> lines;
  final num? rate;
  final double hours;
  final int cleaners;
  final double? billable;
  final double subtotal;
  final num suppliesRate;
  final double supplies;
  final PriceDiscount? discount;
  final double tax, total;

  BookingPrice copyWith({PriceDiscount? discount, double? total}) =>
      BookingPrice(
        providerId: providerId,
        kind: kind,
        lines: lines,
        rate: rate,
        hours: hours,
        cleaners: cleaners,
        billable: billable,
        subtotal: subtotal,
        suppliesRate: suppliesRate,
        supplies: supplies,
        discount: discount,
        tax: tax,
        total: total ?? this.total,
        maxCleaners: maxCleaners,
      );
}

class QuoteLine {
  const QuoteLine({required this.k, required this.amount});

  final String k;
  final double amount;
}

class Quotation {
  Quotation({
    required this.id,
    required this.lines,
    required this.amount,
    required this.status,
    required this.sentAt,
    required this.validUntil,
    required this.note,
  });

  final String id;
  final List<QuoteLine> lines;
  final double amount;

  /// `sent`, `accepted` or `declined`.
  String status;
  final int sentAt, validUntil;

  /// `inspection` or `review`.
  final String note;
  int? decidedAt;
  String? reason;

  /// The API's quotation in full (`quotes.final`); null with the sample.
  QuoteDetail? detail;

  /// Its 3 days are over (`quotes.final.expired`): no Accept any more.
  bool expired = false;

  /// Why it was declined, as a key (`declineReasonKey`: price, time,
  /// other_co, not_needed, other).
  String? reasonKey;
}

/// A material or part on a quotation: `qty` × `price` = `amount`.
class QuoteItem {
  const QuoteItem({
    required this.name,
    required this.qty,
    required this.price,
    required this.amount,
    this.nameAr,
  });

  /// The company's words; [nameAr] when it gave the Arabic too.
  final String name;
  final String? nameAr;
  final num qty;
  final double price, amount;
}

/// What the final quotation says (`quotes.final`): the issue found, the
/// work to do, the materials and parts, the labour and how long it takes.
class QuoteDetail {
  const QuoteDetail({
    this.issue = '',
    this.work = const [],
    this.materials = const [],
    this.parts = const [],
    this.labour,
    this.durationValue,
    this.durationUnit,
    this.vat,
  });

  final String issue;
  final List<String> work;
  final List<QuoteItem> materials, parts;
  final double? labour;

  /// `duration: { value, unit: hours · days }`.
  final num? durationValue;
  final String? durationUnit;

  /// The VAT in the amount, when there is any.
  final double? vat;
}

/// A photo or video the server keeps (`files[]`, `siteVisit.photos`,
/// `finishPhotos`). Private: [url] is loaded with the member's token.
class RemoteFile {
  const RemoteFile({
    required this.id,
    required this.kind,
    required this.name,
    required this.url,
    this.mimeType = '',
    this.sizeBytes = 0,
    this.width,
    this.height,
  });

  /// `image` or `video`.
  final String kind;
  final String id, name, url, mimeType;
  final int sizeBytes;
  final int? width, height;
}

/// What is still owed on a booking (`due`): `outstanding` after the visit
/// (also when the team collected less), or a late cancellation's
/// `late_fee`.
class BookingDue {
  const BookingDue({
    required this.amount,
    required this.reason,
    this.expiresAt,
  });

  final double amount;
  final String reason;
  final int? expiresAt;
}

/// The money as the API breaks it down (`booking.money`).
class BookingMoney {
  const BookingMoney({
    this.subtotal,
    this.discountKind,
    this.discount,
    this.vat,
    this.total,
    this.paymentMethod,
    this.paymentStatus,
    this.collected,
    this.balance,
    this.materials,
    this.services,
  });

  final double? subtotal, discount, vat, total, collected, balance;

  /// The services' part of the subtotal (`money.services`), when sent.
  final double? services;

  /// The cleaning materials (`materials`), when the server names them.
  final double? materials;
  final String? discountKind, paymentMethod, paymentStatus;
}

/// A photo or video of a request that didn't go up
/// (`POST /bookings/{id}/files`), with the server's reason: `too_many`,
/// `photo_too_large`, `video_too_large`, `total_too_large`, `not_allowed`,
/// `closed` (the work has started) or `failed` (offline, anything else).
class FailedUpload {
  const FailedUpload({required this.file, required this.reason});

  final BookingAttachment file;
  final String reason;

  /// Sending it again can work (not refused for good).
  bool get retryable => reason == 'failed';
}

/// A booking's timeline entry (`events[]`).
class BookingEvent {
  const BookingEvent({
    required this.kind,
    this.status,
    this.note,
    required this.at,
  });

  final String kind;
  final String? status, note;
  final int at;
}

class CancelRequest {
  CancelRequest({
    required this.id,
    required this.reason,
    required this.note,
    required this.at,
    required this.fee,
    required this.refund,
    required this.free,
  });

  final String id, reason, note;
  final int at;
  final double fee, refund;
  final bool free;

  /// `pending`, `accepted` or `declined`.
  String status = 'pending';
  int? decidedAt;
  String? answer;
}

class BookingCancel {
  const BookingCancel({
    required this.reason,
    required this.at,
    required this.fee,
  });

  final String reason;
  final int at;
  final double fee;
}

class BookingWhen {
  const BookingWhen({
    required this.date,
    required this.window,
    this.alt,
    this.immediate = false,
  });

  final String date, window;
  final String? alt;
  final bool immediate;
}

/// Which date and time of day Cleany confirmed.
class ConfirmedWhen {
  const ConfirmedWhen({
    required this.date,
    required this.window,
    this.alt = false,
  });

  final String date, window;
  final bool alt;
}

class HistoryEntry {
  const HistoryEntry(this.status, this.at, {this.note});

  final String status;
  final int at;
  final String? note;
}

class ChecklistItem {
  ChecklistItem({
    required this.id,
    required this.label,
    this.state = 'todo',
    this.reason,
  });

  final String id;
  final Bilingual label;

  /// `todo`, `done` or `skipped`.
  String state;
  String? reason;
}

class BookingNotes {
  const BookingNotes({this.access = '', this.parking = '', this.special = ''});

  final String access, parking, special;

  bool get any => access.isNotEmpty || parking.isNotEmpty || special.isNotEmpty;
}

/// A photo or video added to a request.
class BookingAttachment {
  const BookingAttachment({
    required this.kind,
    required this.name,
    this.path,
    this.size = 0,
  });

  /// `image` or `video`.
  final String kind;
  final String name;

  /// On this device, until they're uploaded.
  final String? path;
  final int size;
}

class BookingCustomer {
  const BookingCustomer({
    required this.name,
    this.type = 'individual',
    this.company = '',
    this.email = '',
    this.taxNumber = '',
  });

  final String name, type, company, email, taxNumber;
}

/// One of the customer's saved addresses (`addresses`).
class SavedAddress {
  const SavedAddress({
    this.id,
    this.userId,
    this.kind = 'home',
    this.label = '',
    this.propertyType = 'apartment',
    this.area = '',
    this.zone = '',
    this.street = '',
    this.building = '',
    this.buildingName = '',
    this.unit = '',
    this.floor = '',
    this.pin,
    this.map = '',
    this.lat,
    this.lng,
    this.isDefault = false,
    this.accessNotes = '',
    this.areaName = '',
  });

  /// The area's name as `/addresses` sent it (`area.name`): shown while the
  /// form's area list isn't loaded, never the raw key.
  final String areaName;

  /// The address's standing access notes (gate code, entrance...), up to
  /// 500 characters (`accessNotes`).
  final String accessNotes;

  final String? id, userId;
  final String kind, label, propertyType, area, zone, street, building;
  final String buildingName, unit, floor;

  /// Where on the illustrated map, 0..1 each way.
  final ({double x, double y})? pin;

  /// A Maps link or coordinates, on a booking's copy only.
  final String map;

  /// The door on the real map (Google Maps), when the customer placed it.
  final double? lat, lng;
  final bool isDefault;

  SavedAddress copyWith({
    String? id,
    String? userId,
    String? kind,
    String? label,
    String? propertyType,
    String? area,
    String? zone,
    String? street,
    String? building,
    String? buildingName,
    String? unit,
    String? floor,
    ({double x, double y})? pin,
    bool clearPin = false,
    String? map,
    double? lat,
    double? lng,
    bool? isDefault,
    String? accessNotes,
    String? areaName,
  }) => SavedAddress(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    propertyType: propertyType ?? this.propertyType,
    area: area ?? this.area,
    zone: zone ?? this.zone,
    street: street ?? this.street,
    building: building ?? this.building,
    buildingName: buildingName ?? this.buildingName,
    unit: unit ?? this.unit,
    floor: floor ?? this.floor,
    pin: clearPin ? null : pin ?? this.pin,
    map: map ?? this.map,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    isDefault: isDefault ?? this.isDefault,
    accessNotes: accessNotes ?? this.accessNotes,
    areaName: areaName ?? (area == null ? this.areaName : ''),
  );
}

class Refund {
  Refund({
    required this.amount,
    required this.at,
    required this.ref,
    this.status = 'pending',
  });

  final double amount;
  final int at;
  final String ref;

  /// `pending` or `done`.
  String status;
  int? doneAt;
}

class PaymentCard {
  const PaymentCard({required this.brand, this.last4});

  final String brand;

  /// Null for a card machine (`terminal`).
  final String? last4;
}

class Payment {
  Payment({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.method,
    required this.amount,
    required this.status,
    this.card,
    this.txn,
    this.receiptNo,
    this.paidAt,
    required this.createdAt,
    this.shopOrderId,
    this.ref,
    List<PaymentPart>? parts,
  }) : parts = parts ?? [];

  final String id, bookingId, userId;

  /// A Cleany Shop order's payment (`source: shop`), not a booking's.
  final String? shopOrderId;

  /// The booking's or order's reference (`ref`).
  final String? ref;

  /// Each collection when there were several (the cash taken in parts),
  /// oldest first; empty for one.
  final List<PaymentPart> parts;

  /// `online`, `cash`, `card_on_site` or `pay_link`.
  final String method;
  double amount;
  String status;
  PaymentCard? card;
  String? txn, receiptNo, paidVia, collectedBy;

  /// The receipt's seller (`GET /bookings/{id}/receipt` `company`): its
  /// name, address and phone; null until read, or not sent.
  Bilingual? sellerName;
  String? sellerAddress, sellerPhone;

  /// The receipt has answered (or failed): its seller is known, or none.
  bool receiptRead = false;
  int? paidAt, collectedAt;
  double fee = 0;
  final refunds = <Refund>[];
  final int createdAt;
}

/// One collection of a payment taken in parts.
class PaymentPart {
  const PaymentPart({required this.at, required this.amount});

  final int at;
  final double amount;
}

class BookingReview {
  const BookingReview({
    required this.id,
    required this.bookingId,
    required this.rating,
    required this.comment,
    required this.status,
    required this.at,
    this.tags = const [],
  });

  final String id, bookingId, comment, status;
  final int rating, at;
  final List<String> tags;
}

/// The first, indicative quotation of a request priced by quotation
/// (`quotes.initial`): a range, before the free site visit.
class InitialQuote {
  const InitialQuote({
    required this.amount,
    this.min,
    this.max,
    required this.status,
  });

  final double amount;
  final double? min, max;

  /// As the API sends it (`sent`, `approved`, `declined`).
  final String status;
}

/// The free site visit before the final quotation (`siteVisit`).
class SiteVisit {
  const SiteVisit({
    this.start,
    this.end,
    required this.status,
    this.technician = '',
    this.technicianAr,
    this.issue = '',
    this.findings = '',
    this.photos = const [],
  });

  final DateTime? start, end;
  final String status, technician, issue;

  /// The technician's Arabic name (`technicianAr`, or the team member's
  /// `nameAr`), when known.
  final String? technicianAr;

  /// The technician's name in the app's language.
  String technicianIn({required bool ar}) =>
      ar && (technicianAr ?? '').isNotEmpty ? technicianAr! : technician;

  /// The inspection's notes and photos (`findings`, `photos`).
  final String findings;
  final List<RemoteFile> photos;
}

/// One of the customer's bookings.
class Booking {
  Booking({
    required this.id,
    required this.ref,
    required this.providerId,
    required this.userId,
    required this.serviceId,
    required this.lines,
    required this.hours,
    required this.cleaners,
    required this.start,
    required this.end,
    required this.address,
    required this.notes,
    required this.contactPhone,
    required this.supplies,
    required this.price,
    required this.payMethod,
    required this.status,
    required this.history,
    required this.staff,
    required this.checklist,
    required this.createdAt,
    this.external = false,
    this.source,
    this.form,
    this.family,
    this.category,
    this.types = const [],
    this.timeSet,
    this.when,
    this.addressId,
    this.customer,
    this.equipment,
    this.attachments = const [],
    this.pricing,
    this.quote,
    this.paymentId,
    this.idem,
    this.companyName,
    this.hoursSent = true,
  });

  final String id, ref, providerId;

  /// False for a quotation the API gave no length yet: [hours] is then
  /// only the app's working value and isn't shown.
  final bool hoursSent;

  /// The company's name as the API sends it, for a company the catalogue
  /// doesn't list (any more).
  final String? companyName;
  final String? userId;
  final String serviceId;
  final List<BookingLine> lines;
  final double hours;
  final int cleaners;
  int start, end;
  final SavedAddress address;
  final BookingNotes notes;
  final String contactPhone;
  final bool supplies;
  BookingPrice? price;
  final String payMethod;
  String status;
  final List<HistoryEntry> history;
  List<String> staff;
  final List<ChecklistItem> checklist;
  final int createdAt;
  final bool external;

  /// `form` for a booking-form request.
  final String? source;
  final BookingPayload? form;
  final String? family, category;
  final List<String> types;

  /// False until the arrival time is confirmed; null on older visits.
  bool? timeSet;
  BookingWhen? when;
  ConfirmedWhen? confirmedWhen;
  final String? addressId;
  final BookingCustomer? customer;
  final String? equipment;
  final List<BookingAttachment> attachments;

  /// `estimate` or `quote`.
  final String? pricing;
  Quotation? quote;
  String? paymentId;
  final String? idem;

  int? arrivedAt, startedAt, completedAt, onWayAt;
  int rescheduled = 0;
  CancelRequest? cancelRequest;
  BookingCancel? cancel;
  String? reviewId;

  /// From the API: the initial quotation and the site visit, and which of
  /// the customer's decisions are open now (`can`).
  InitialQuote? initialQuote;
  SiteVisit? siteVisit;
  bool canApproveVisit = false;
  bool canDeclineVisit = false;

  /// From the API: whether the visit can still be rated (`can.review`);
  /// null with the sample (its own 21-day window).
  bool? canReview;

  /// From the API (null or empty with the sample): the photos and videos
  /// sent with the request, the team's photos of the finished work, what
  /// is still owed, the money's breakdown, the timeline, the team with
  /// their job titles, until when it can be rated, the company's reason
  /// when it couldn't do it, and `can.acceptFinal` / `declineFinal`.
  List<RemoteFile> files = const [];
  List<RemoteFile> finishPhotos = const [];
  BookingDue? due;
  BookingMoney? money;
  List<BookingEvent> events = const [];
  List<TeamMember> team = const [];
  int? reviewUntil;
  String? cancelReason;

  /// The server's own name for the status (`statusLabel`), shown for a
  /// status the app doesn't know (`updated`).
  String? statusLabel;

  /// `policy.siteVisitFee` on the detail (C160): 0 on a quotation booking
  /// whose inspection is free, a fee in QAR, null on a priced booking.
  num? siteVisitFee;
  int? timeConfirmedAt, cancelledAt;
  bool? canAcceptQuote, canDeclineQuote;

  /// `can.receipt`: a receipt can be read now; null with the sample.
  bool? canReceipt;

  /// The server's tab for it (`GET /bookings?tab=`), when listed there.
  String? serverTab;

  /// The company's name in both languages (`company.nameEn` / `nameAr`),
  /// for a company the catalogue doesn't list.
  Bilingual? companyNames;

  bool get isForm => source == 'form';

  /// `isTentative`.
  bool get tentative => timeSet == false && when != null;

  DateTime get startAt => msToDate(start);
  DateTime get endAt => msToDate(end);
}

class CancelQuote {
  const CancelQuote({
    required this.allowed,
    this.reason,
    this.free = false,
    this.fee = 0,
    this.refund = 0,
    this.deadline,
    this.feePct,
  });

  final bool allowed;
  final String? reason;
  final bool free;
  final double fee, refund;
  final int? deadline;

  /// The late fee in percent, when known (the server's `cancel.feePct`
  /// once it applies); null: the words leave it out.
  final int? feePct;
}

class RescheduleRule {
  const RescheduleRule({
    required this.allowed,
    this.reason,
    this.deadline,
    this.tentative = false,
    this.minHours,
  });

  final bool allowed;
  final String? reason;
  final int? deadline;
  final bool tentative;

  /// How many hours before the start changes close, when known (the
  /// server's `reschedule.until`); null: the words leave it out.
  final int? minHours;
}

/// One bookable start, for `slotsFor`.
class VisitSlot {
  const VisitSlot({
    required this.start,
    required this.end,
    this.reason,
    this.promo,
  });

  final int start, end;
  final String? reason, promo;

  bool get ok => reason == null;
}

/// Morning, afternoon or evening on a day.
class WindowInfo {
  const WindowInfo({
    required this.k,
    this.span,
    required this.ok,
    this.reason,
    this.start,
    this.promo = false,
  });

  final String k;
  final List<int>? span;
  final bool ok;
  final String? reason;
  final int? start;
  final bool promo;
}

class DayInfo {
  const DayInfo({
    required this.day,
    required this.any,
    required this.promo,
    this.noTeam = false,
  });

  final String day;
  final bool any, promo;

  /// Nothing open because no team can do these services then (`no_team`),
  /// not because it's booked up.
  final bool noTeam;
}

class EarliestWindowInfo {
  const EarliestWindowInfo({
    required this.day,
    required this.window,
    this.start,
  });

  final String day, window;
  final int? start;
}

/// `form.price`.
class FormPrice {
  const FormPrice({
    required this.pricing,
    this.reason,
    this.price,
    this.pending = false,
    this.error,
  });

  final String pricing;

  /// The server couldn't price it (`POST /estimate` failed, say a
  /// VALIDATION_ERROR): its reason, instead of waiting forever.
  final String? error;
  final String? reason;
  final BookingPrice? price;

  /// The server's estimate is being read: no price to show yet.
  final bool pending;
}

class FormCheckout {
  const FormCheckout({required this.id, required this.price});

  final String id;
  final BookingPrice price;
}

class CardDetails {
  const CardDetails({required this.number});

  final String number;
}

class SubmitOptions {
  const SubmitOptions({
    this.providerId = 'cleany',
    this.addressId,
    this.attachments = const [],
    this.checkoutId,
    this.payLater,
    this.idem,
    this.termsVersion,
    this.onUpload,
    this.savedAccessNotes,
  });

  /// The saved address's own access notes (the server has them already):
  /// not repeated in the instructions.
  final String? savedAccessNotes;

  final String providerId;
  final String? addressId, checkoutId, payLater, idem;
  final List<BookingAttachment> attachments;

  /// The Terms version shown on the last step (`termsVersion`).
  final int? termsVersion;

  /// The photos and videos going up after the booking is made: which one
  /// (from 0) of how many, and how far it is (0..1).
  final void Function(int index, int count, double progress)? onUpload;
}

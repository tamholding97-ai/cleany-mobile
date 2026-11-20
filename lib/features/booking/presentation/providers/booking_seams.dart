// What other features read from the bookings, in their own shapes.
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/locale_provider.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../home/domain/entities/upcoming_visit.dart';
import '../../../profile/domain/entities/account_entities.dart'
    hide SavedAddress;
import '../../../profile/domain/repositories/account_repository.dart';
import '../../../shop/domain/entities/shop_entities.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/services/booking_engine.dart';
import 'booking_providers.dart';

Bilingual _lineName(Catalog c, BookingLine l) {
  if (l.kitType != null) {
    final api = c.typeName(l.kitType);
    if (api != null) return api;
    final t = BK.typeOf(l.kitType)?.type;
    return Bilingual(BK.L(t, 'en'), BK.L(t, 'ar'));
  }
  return c.serviceById(l.serviceId)?.name ?? const Bilingual('', '');
}

/// `visitSvc`'s picture for a booking.
({String? img, String? pos, String? icon, int? tint}) _look(
  Catalog c,
  Booking b,
) {
  final first = b.lines.isEmpty ? null : b.lines.first;
  final base = c.serviceById(first?.serviceId ?? b.serviceId);
  if (b.category == null) {
    return (img: base?.img, pos: base?.pos, icon: base?.icon, tint: null);
  }
  final look = c.lookOf(b.category);
  return (
    img: look?.img,
    pos: look?.pos ?? base?.pos,
    icon: first != null
        ? (first.kitType != null
              ? c.typeIcon(first.kitType!)
              : c.serviceById(first.serviceId)?.icon ?? 'broom')
        : look?.icon,
    tint: look?.tint,
  );
}

/// `upcoming[0]`: Home's "Your next visit".
UpcomingVisit? nextUpcomingVisit(BookingData? data, int now) =>
    upcomingVisits(data, now, max: 1).firstOrNull;

/// The customer's upcoming visits, soonest first, at most [max] (Home's
/// "Your next visit" deck).
List<UpcomingVisit> upcomingVisits(BookingData? data, int now, {int max = 5}) {
  if (data == null) return const [];
  final list =
      data.repo
          .list()
          .where((b) => upcomingStatuses.contains(b.status) && b.end > now)
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  return [for (final b in list.take(max)) _visitOf(data, b)];
}

UpcomingVisit _visitOf(BookingData data, Booking b) {
  final look = _look(data.catalog, b);
  final names = [for (final l in b.lines) _lineName(data.catalog, l)];
  return UpcomingVisit(
    id: b.id,
    status: b.status,
    name: Bilingual(
      names.map((n) => n.en).join(' + '),
      names.map((n) => n.ar).join(' + '),
    ),
    providerId: b.providerId,
    img: look.img,
    pos: look.pos,
    icon: look.icon,
    tint: look.tint,
    start: b.startAt,
    end: b.endAt,
    date: b.when?.date,
    window: b.when?.window,
    hours: b.hoursSent ? b.hours : null,
    team: [
      for (final e in data.repo.teamOf(b))
        VisitTeamMember(name: e.name, short: e.short, tone: e.tone),
    ],
    quotePricing: b.pricing == 'quote',
    timeSet: b.timeSet != false,
  );
}

/// `!isNew`: has the customer made a booking that wasn't cancelled?
bool customerHasBookings(BookingData? data) =>
    data != null && data.repo.list().any((b) => b.status != 'cancelled');

/// The saved addresses as Home's pill shows them.
List<HomeAddress> homeAddressesOf(Ref ref, List<SavedAddress> list) {
  final code =
      ref.watch(localeProvider)?.languageCode ??
      PlatformDispatcher.instance.locale.languageCode;
  final lang = code == 'ar' ? 'ar' : 'en';
  final l = lookupAppLocalizations(Locale(lang));
  return [
    for (final a in list)
      HomeAddress(
        id: a.id!,
        label: a.label.isNotEmpty
            ? a.label
            : switch (a.kind) {
                'work' => l.addrWork,
                'home' => l.addrHome,
                // Unlabelled: its building, else its area (not "Other").
                _ when a.buildingName.isNotEmpty => a.buildingName,
                _ => homeAreaName(a, lang),
              },
        line: [
          a.buildingName,
          homeAreaName(a, lang),
        ].where((x) => x.isNotEmpty).join(l.listSep),
        propertyType: a.propertyType,
      ),
  ];
}

/// The area's name from the form's list, else the one `/addresses` sent;
/// never the raw key (the_pearl) while the form is still loading.
String homeAreaName(SavedAddress a, String lang) {
  final key = areaToKit(a.area) ?? a.area;
  final name = BK.optLabel('areas', key, lang);
  if (name != key && name != a.area) return name;
  return a.areaName.isNotEmpty ? a.areaName : '';
}

ShopAddress toShopAddress(SavedAddress a) => ShopAddress(
  id: a.id ?? '',
  kind: a.kind,
  label: a.label,
  propertyType: a.propertyType,
  area: a.area,
  zone: a.zone,
  street: a.street,
  building: a.building,
  buildingName: a.buildingName,
  unit: a.unit,
  isDefault: a.isDefault,
);

ShopVisit toShopVisit(Booking b) => ShopVisit(
  bookingId: b.id,
  ref: b.ref,
  from: b.startAt,
  to: b.endAt,
  address: toShopAddress(b.address),
  status: b.status,
  startedAt: b.startedAt == null ? null : msToDate(b.startedAt!),
  completedAt: b.completedAt == null ? null : msToDate(b.completedAt!),
);

/// The nearest confirmed visit by Cleany's own team; the shop applies its
/// own cut-offs.
ShopVisit? nextShopVisit(BookingData? data, int now) {
  if (data == null) return null;
  final list =
      data.repo
          .list()
          .where(
            (b) =>
                Catalog.isCleany(b.providerId) &&
                const ['confirmed', 'assigned'].contains(b.status) &&
                b.timeSet != false &&
                b.start > now,
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  return list.isEmpty ? null : toShopVisit(list.first);
}

/// Bookings and payments for Profile, Support and Updates.
class BookingAccountSource implements AccountBookingsSource {
  BookingAccountSource(this._ref);

  final Ref _ref;

  Future<BookingRepository> get _repo =>
      _ref.read(bookingRepositoryProvider.future);

  @override
  Future<List<AccountBooking>> bookings() async {
    final repo = await _repo;
    final catalog = await _ref.read(catalogProvider.future);
    return [
      for (final b in repo.list())
        () {
          final look = _look(catalog, b);
          final area = serviceAreaById(b.address.area)?.name;
          final tentative = b.tentative;
          return AccountBooking(
            id: b.id,
            ref: b.ref,
            providerId: b.providerId,
            status: b.status,
            start: b.startAt,
            lines: [for (final l in b.lines) _lineName(catalog, l)],
            area: area ?? const Bilingual('', ''),
            img: look.img,
            pos: look.pos,
            icon: look.icon ?? 'broom',
            tint: look.tint,
            team: [
              for (final e in repo.teamOf(b))
                AccountTeamMember(
                  id: e.id,
                  name: e.name,
                  short: e.short,
                  tone: e.tone,
                ),
            ],
            family: b.family ?? 'cleaning',
            isQuote: b.pricing == 'quote',
            window: tentative
                ? Bilingual(
                    BK.windowText(b.when!.date, b.when!.window, 'en'),
                    BK.windowText(b.when!.date, b.when!.window, 'ar'),
                  )
                : null,
            reviewed: b.reviewId != null,
          );
        }(),
    ];
  }

  @override
  Future<List<AccountPayment>> payments() async {
    final repo = await _repo;
    final list = <Payment>[
      for (final b in repo.list())
        if (repo.payment(b) case final p? when p.status != 'void') p,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [for (final p in list) _accountPayment(p)];
  }

  static AccountPayment _accountPayment(Payment p) => AccountPayment(
    id: p.id,
    bookingId: p.bookingId,
    method: p.method,
    amount: p.amount,
    status: p.status,
    createdAt: msToDate(p.createdAt),
    paidAt: p.paidAt == null ? null : msToDate(p.paidAt!),
    collectedAt: p.collectedAt == null ? null : msToDate(p.collectedAt!),
    paidVia: p.paidVia,
    receiptNo: p.receiptNo,
    shopOrderId: p.shopOrderId,
    ref: p.ref,
  );

  @override
  Future<ApiResult<Paged<AccountPayment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  }) async {
    final repo = await _repo;
    final r = await repo.paymentsPage(page: page, pageSize: pageSize);
    return r.map(
      (p) => Paged(
        items: [
          for (final x in p.items)
            if (x.status != 'void') _accountPayment(x),
        ],
        total: p.total,
        page: p.page,
        hasMore: p.hasMore,
      ),
    );
  }

  @override
  Future<ApiResult<void>> submitReview(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
  }) async {
    final repo = await _repo;
    return repo.submitReview(
      bookingId,
      rating: rating,
      tags: tags,
      comment: comment,
    );
  }
}

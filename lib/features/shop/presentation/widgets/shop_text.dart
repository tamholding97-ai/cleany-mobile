import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../domain/entities/shop_entities.dart';

/// The shop's words: `shop.jsx`'s small helpers.
extension ShopText on BuildContext {
  /// `productsLabel`: 1 product / 2 products, with the Arabic forms.
  String productsLabel(int n) =>
      fmt.countLabel(n, '1 product', '{n} products', const {
        'one': 'منتج واحد',
        'two': 'منتجان',
        'few': '{n} منتجات',
        'many': '{n} منتجًا',
        'other': '{n} منتج',
      });

  /// "10 AM–2 PM", "4–6 PM" (one AM/PM when both ends share it).
  String slotText(DateTime from, DateTime to) {
    final ar = fmt.isAr;
    final a = Fmt.qatar(from);
    final b = Fmt.qatar(to);
    String h(DateTime d) {
      final hh = d.hour % 12 == 0 ? 12 : d.hour % 12;
      return d.minute > 0
          ? '$hh:${d.minute.toString().padLeft(2, '0')}'
          : '$hh';
    }

    String m(DateTime d) =>
        ar ? (d.hour >= 12 ? 'م' : 'ص') : (d.hour >= 12 ? 'PM' : 'AM');
    return m(a) == m(b)
        ? '${h(a)}–${h(b)} ${m(b)}'
        : '${h(a)} ${m(a)}–${h(b)} ${m(b)}';
  }

  /// "today" and "tomorrow" in the middle of an English sentence.
  String relLower(DateTime t) {
    final s = relDay(t);
    return !fmt.isAr && (s == l10n.today || s == l10n.tomorrow)
        ? s.toLowerCase()
        : s;
  }

  /// "Tomorrow, 10 AM–2 PM" (or lower case inside a sentence).
  String whenText(DateTime from, DateTime to, {bool inside = false}) =>
      '${inside ? relLower(from) : relDay(from)}${l10n.comma} ${slotText(from, to)}';

  String orderWhen(ShopOrder o, {bool inside = false}) =>
      whenText(o.delivery.from, o.delivery.to, inside: inside);

  /// `orderTitle`.
  /// The status's own words; one the app doesn't know: the server's
  /// label, else a neutral "Order updated" (never the raw key).
  String orderTitle(ShopOrder o) => o.status == ShopStatus.out && o.isVisit
      ? l10n.spStWithTeam
      : ShopStatus.isKnown(o.status)
      ? t('sp_st_${o.status}')
      : o.statusLabel ?? l10n.spStUpdated;

  String stockLine(ShopProduct p) => switch (p.state) {
    StockState.out => l10n.spOut,
    StockState.low => l10n.spLeft(p.left),
    StockState.inStock => l10n.spIn,
  };

  /// `errText`.
  String shopError(AppException e) {
    // Offline or too slow: said so, not "Something went wrong".
    if (e is NoInternetException || e is NetworkTimeoutException) {
      return apiErrorText(this, e);
    }
    final code = e.errorCode ?? '';
    if (code == 'out_of_stock') {
      final left = _leftInStock(e);
      return left != null && left > 0 ? l10n.spELeft(left) : l10n.spEOut;
    }
    return switch (code) {
      // The sample's key carries the limit; the API's message says it.
      'max_qty' => switch (_query(e, 'max')) {
        final max? => l10n.spEMaxQty(max),
        _ when !e.message.startsWith('t:') && e.message.isNotEmpty => e.message,
        // Anything else: in the screens' words, else the server's.
        _ => apiErrorText(this, e),
      },
      'shop_closed' => l10n.spEShopClosed,
      'cart_other_store' => l10n.msCartOther,
      'min_order' => switch (_query(e, 'min')) {
        final min? => l10n.msEMinOrder(fmt.money(min)),
        _ when !e.message.startsWith('t:') && e.message.isNotEmpty => e.message,
        _ => apiErrorText(this, e),
      },
      'price_changed' => l10n.spEPriceChanged,
      'window_closed' => l10n.spEWindowClosed,
      'visit_unavailable' => l10n.spEVisitUnavailable,
      'cart_empty' => l10n.spECartEmpty,
      'too_late' => l10n.spETooLate,
      'already_cancelled' => l10n.spEAlreadyCancelled,
      'card_off' => l10n.spECardOff,
      'no_address' => l10n.spENoAddress,
      'outside_area' => l10n.spEOutsideArea,
      'card_declined' => l10n.spECardDeclined,
      'card_invalid' => l10n.spECardInvalid,
      _ => l10n.errGeneric,
    };
  }

  int? _leftInStock(AppException e) => _query(e, 'left');

  /// A number in a sample message key (`t:err_max_qty?max=10`).
  int? _query(AppException e, String name) {
    if (!e.message.startsWith('t:')) return null;
    final q = Uri.parse(e.message.substring(2)).queryParameters[name];
    return q == null ? null : int.tryParse(q);
  }

  /// "Cancelled by you / by Cleany" (`cancel.by`, C144); null when the
  /// server didn't say.
  String? cancelledByText(ShopOrder o) => switch (o.cancelledBy) {
    'you' => l10n.spCancelledByYou,
    'cleany' => l10n.spCancelledByCleany,
    _ => null,
  };

  /// "Cancelled by Cleany · Out of stock": who and why, as sent.
  String? cancelLine(ShopOrder o) {
    final parts = [
      ?cancelledByText(o),
      if ((o.cancelReason ?? '').isNotEmpty) iso(o.cancelReason!),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// `addrLabel`.
  String addrLabel(ShopAddress a) =>
      a.label.isNotEmpty && kindOfLabel(a.label) == null
      ? a.label
      : switch (kindOfLabel(a.label) ?? a.kind) {
          'work' => l10n.addrWork,
          'office' => l10n.addrOffice,
          'home' => l10n.addrHome,
          'other' when a.label.isNotEmpty => l10n.addrOther,
          // Unlabelled: its building, else its area (not "Other").
          _ when a.buildingName.isNotEmpty => a.buildingName,
          _ => BK.optLabel(
            'areas',
            areaToKit(a.area) ?? a.area,
            fmt.isAr ? 'ar' : 'en',
          ),
        };

  /// The address's area alone ("Al Sadd"), for "Deliver to".
  String addrArea(ShopAddress a) =>
      BK.optLabel('areas', areaToKit(a.area) ?? a.area, fmt.isAr ? 'ar' : 'en');

  /// `addrLine`.
  String addrLine(ShopAddress a) => [
    if (a.buildingName.isNotEmpty) iso(a.buildingName),
    // The area's name from the form's areas (the server's in API mode).
    BK.optLabel('areas', areaToKit(a.area) ?? a.area, fmt.isAr ? 'ar' : 'en'),
  ].where((x) => x.isNotEmpty).join(l10n.listSep);
}

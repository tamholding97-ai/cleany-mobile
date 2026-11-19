import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../profile/domain/entities/account_entities.dart';
import '../../../profile/presentation/widgets/booking_text.dart';
import '../../../shop/presentation/widgets/shop_text.dart';
import '../../domain/entities/inbox_entities.dart';

const _icons = {
  'welcome': 'sparkle',
  'booking_received': 'calCheck',
  'booking_confirmed': 'sealFill',
  'booking_assigned': 'users',
  'reminder': 'bell',
  'job_started': 'play',
  'job_completed': 'sparkle',
  'booking_cancelled': 'calX',
  'booking_rescheduled': 'calendar',
  'booking_unable': 'warning',
  'refund_started': 'card',
  'refund_done': 'card',
  'ticket_created': 'chat',
  'ticket_update': 'chat',
  'ticket_resolved': 'seal',
  'quote_received': 'wrench',
  'quote_update': 'wrench',
  'promo_morning': 'sunset',
  'deletion_requested': 'trash',
  'pay_link': 'link',
  'cancel_requested': 'calX',
  'cancel_accepted': 'calX',
  'cancel_declined': 'calCheck',
  'request_received': 'calCheck',
  'time_confirmed': 'sealFill',
  'quote_ready': 'invoice',
  'quote_accepted': 'checkCircle',
  'quote_declined': 'xcircle',
  'team_on_way': 'car',
  'shop_placed': 'bag',
  'shop_packed': 'package',
  'shop_out': 'truck',
  'shop_delivered': 'checkCircle',
  'shop_cancelled': 'xcircle',
  'shop_moved': 'calendar',
};

class NotifText {
  const NotifText(this.icon, this.title, this.body);

  final AppIcon icon;
  final String title, body;
}

/// `describe`: a stored event in the reader's language.
NotifText describeNotif(
  BuildContext context,
  AppNotification n, {
  required List<AccountBooking> bookings,
  Catalog? catalog,
}) {
  // Worded by the server already (`GET /notifications`).
  if (n.title != null) {
    return NotifText(
      AppIcon.fromName(_icons[n.kind] ?? 'bell') ?? AppIcon.bell,
      n.title!,
      n.body ?? '',
    );
  }
  final fmt = context.fmt;
  final l = context.l10n;
  String money(num v) => fmt.money(v, exact: true);
  final amount = n.amount != null ? money(n.amount!) : '';

  if (n.kind.startsWith('shop_')) return _describeShop(context, n, amount);

  final b = bookings.where((x) => x.id == n.bookingId).firstOrNull;
  final team = b == null ? const <String>[] : b.team.map((e) => fmt.l(e.short));
  final names = team.length > 1
      ? team.take(team.length - 1).join(l.listSep) + l.andLast + team.last
      : team.isEmpty
      ? l.yourTeam
      : team.first;
  AccountTeamMember? staff;
  for (final m in b?.team ?? const <AccountTeamMember>[]) {
    if (m.id == n.staffId) staff = m;
  }
  // The booking's own company (never Cleany by default).
  final company =
      catalog == null ||
          b == null ||
          !catalog.companies.any((c) => c.id == b.providerId)
      ? ''
      : fmt.l(catalog.companyById(b.providerId).name);
  final p = <String, Object?>{
    'svc': b?.visitName(fmt) ?? '',
    'when': b?.whenFull(fmt) ?? '',
    'time': b == null ? '' : fmt.time(b.start),
    'names': names,
    'name': staff != null ? fmt.l(staff.short) : names,
    'area': b == null ? '' : fmt.l(b.area),
    'company': company,
    'quotes': '',
    'ref': n.ref ?? '',
    'amount': amount,
  };
  final variant = n.kind == 'request_received' && (b?.isQuote ?? false)
      ? '_quote'
      : n.kind == 'booking_assigned' && b != null && b.family != 'cleaning'
      ? '_tech'
      : '';
  final title = context.t('n_${n.kind}_t', p);
  var body = context.t('n_${n.kind}_b$variant', p);
  final fee = n.fee ?? 0;
  if ((n.kind == 'booking_cancelled' || n.kind == 'cancel_accepted') &&
      fee > 0) {
    body += ' ${l.nFeeNote(money(fee))}';
  }
  if (n.kind == 'cancel_accepted' && (n.amount ?? 0) > 0) {
    body += ' ${l.nRefundNote(amount)}';
  }
  if (n.kind == 'cancel_requested' && fee > 0) {
    body += ' ${l.nFeeIfAccepted(money(fee))}';
  }
  if (n.kind == 'booking_rescheduled' && (n.diff ?? 0) != 0) {
    final key =
        '${n.diff! > 0 ? 'n_diff_more' : 'n_diff_less'}${n.later ? '_later' : ''}';
    body += ' ${context.t(key, {'amount': money(n.diff!.abs())})}';
  }
  return NotifText(
    AppIcon.fromName(_icons[n.kind] ?? 'bell') ?? AppIcon.bell,
    title,
    body,
  );
}

NotifText _describeShop(
  BuildContext context,
  AppNotification n,
  String amount,
) {
  final o = n.order;
  final l = context.l10n;
  final visit = o?.isVisit ?? false;
  final when = o == null
      ? ''
      : visit
      ? '${context.relLower(o.delivery.from)}${l.comma} ${context.fmt.time(o.delivery.from)}'
      : context.orderWhen(o, inside: true);
  final p = <String, Object?>{
    'ref': n.ref ?? '',
    'when': when,
    'amount': amount,
  };
  final hasVisitBody =
      visit &&
      (n.kind == 'shop_placed' ||
          n.kind == 'shop_packed' ||
          n.kind == 'shop_out');
  var body = context.t('n_${n.kind}_b${hasVisitBody ? '_visit' : ''}', p);
  if (n.kind == 'shop_cancelled' && n.amount != null) {
    body += ' ${l.nShopRefundNote(amount)}';
  }
  final title = context.t(
    'n_${n.kind}_t${n.kind == 'shop_out' && visit ? '_visit' : ''}',
    p,
  );
  return NotifText(
    AppIcon.fromName(_icons[n.kind] ?? 'bag') ?? AppIcon.bag,
    title,
    body,
  );
}

import '../../../app/router/app_routes.dart';
import '../domain/entities/inbox_entities.dart';

/// Where a notification opens: a page pushed over the current one, or a
/// tab gone to.
class NotificationTarget {
  const NotificationTarget.push(this.location) : tab = false;
  const NotificationTarget.tab(this.location) : tab = true;

  final String location;
  final bool tab;
}

/// The page a notification opens, the same from the bell and from a tapped
/// push (`InboxItem.data`: `screen` with `shopOrderId`, `bookingId`,
/// `supportRequestId` or `updateId`); null when it names none.
NotificationTarget? notificationTarget(AppNotification n) {
  if (n.orderId case final id?) {
    return NotificationTarget.push(AppRoutes.shopOrderOf(id));
  }
  if (n.bookingId case final id?) {
    return NotificationTarget.push(AppRoutes.bookingOf(id));
  }
  if (n.ticketId case final id?) {
    return NotificationTarget.push(AppRoutes.ticketOf(id));
  }
  if (n.data['screen'] == 'update') {
    return const NotificationTarget.push(AppRoutes.updates);
  }
  if (n.kind == 'deletion_requested') {
    return const NotificationTarget.tab(AppRoutes.profileTab);
  }
  return null;
}

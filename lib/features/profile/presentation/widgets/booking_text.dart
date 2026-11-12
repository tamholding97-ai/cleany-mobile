import '../../../../core/utils/i18n.dart';
import '../../domain/entities/account_entities.dart';

/// `ui/visit.jsx` for the bookings these screens show.
extension AccountBookingText on AccountBooking {
  /// `visitName`: "Deep Cleaning + Office Cleaning".
  String visitName(Fmt fmt) => lines.map(fmt.l).join(' + ');

  /// `visitShort`: "Deep Cleaning +1".
  String visitShort(Fmt fmt) => lines.length > 1
      ? '${fmt.l(lines.first)} ${iso('+${lines.length - 1}')}'
      : fmt.l(lines.first);

  /// `whenFull`.
  String whenFull(Fmt fmt) => window != null
      ? '${fmt.date(start)} · ${fmt.l(window)}'
      : '${fmt.date(start)}, ${fmt.time(start)}';
}

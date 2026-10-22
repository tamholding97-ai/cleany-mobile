import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/presentation/view/models/service_booking_selection.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';

/// Maps API `HH:mm:ss` or `HH:mm` to hour component for `start_time` (int).
int? parseHourFromClock(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final p = raw.trim().split(':');
  if (p.isEmpty) return null;
  return int.tryParse(p[0]);
}

int _parseMinutes(String? raw) {
  if (raw == null) return 0;
  final p = raw.trim().split(':');
  if (p.length < 2) return 0;
  return int.tryParse(p[1]) ?? 0;
}

/// Adds [hours] (whole hours) to [start] clock string; returns `HH:mm:ss`.
String addWholeHoursToClock(String? start, int hours) {
  final h = parseHourFromClock(start) ?? 0;
  final m = _parseMinutes(start);
  final totalMin = h * 60 + m + hours * 60;
  final eh = totalMin ~/ 60;
  final em = totalMin % 60;
  return '${eh.toString().padLeft(2, '0')}:${em.toString().padLeft(2, '0')}:00';
}

/// Builds [ServiceBookingSelection] for the extension segment: starts at current order [endTime].
ServiceBookingSelection buildExtensionSelection(Order o, int extensionHours) {
  final date = o.bookingDate!;
  final start = o.endTime ?? o.startTime ?? '08:00:00';
  final end = addWholeHoursToClock(start, extensionHours);
  final slotLabel = '$start – $end';
  final av = Availability(
    id: o.id,
    companyId: o.companyId,
    serviceId: o.serviceId,
    startTime: start,
    endTime: end,
    isAvailable: 1,
  );
  return ServiceBookingSelection(
    bookingDate: date,
    startTimeHour: parseHourFromClock(start) ?? 0,
    slotLabel: slotLabel,
    availability: av,
  );
}

int billableHoursForExtendOptionIndex(int index) {
  switch (index) {
    case 0:
      return 1;
    case 1:
      return 1;
    case 2:
      return 2;
    case 3:
      return 4;
    default:
      return 1;
  }
}

String extensionNotesPrefix(int optionIndex) {
  if (optionIndex == 0) return '30-minute extension. ';
  return '';
}

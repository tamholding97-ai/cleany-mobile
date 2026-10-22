import 'package:Cleany/features/home/data/models/available_solots_model.dart';

/// Maps API `day_of_week` (MON, SATUR, …) to Dart [DateTime.weekday] (Mon=1 … Sun=7).
int? apiDayStringToWeekday(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final r = raw.trim().toUpperCase();
  if (r.startsWith('MON')) return DateTime.monday;
  if (r.startsWith('TUE')) return DateTime.tuesday;
  if (r.startsWith('WED')) return DateTime.wednesday;
  if (r.startsWith('THU')) return DateTime.thursday;
  if (r.startsWith('FRI')) return DateTime.friday;
  if (r.startsWith('SAT')) return DateTime.saturday;
  if (r.startsWith('SUN')) return DateTime.sunday;
  return null;
}

bool availabilityIsActive(Availability a) {
  final v = a.isAvailable;
  return v == null || v == 1;
}

List<DateTime> nextSevenCalendarDays() {
  final now = DateTime.now();
  final t = DateTime(now.year, now.month, now.day);
  return List.generate(7, (i) => t.add(Duration(days: i)));
}

bool calendarDateHasAvailability(DateTime date, List<Availability> all) {
  final w = date.weekday;
  return all.any(
    (a) => availabilityIsActive(a) && apiDayStringToWeekday(a.dayOfWeek) == w,
  );
}

int? parseTimeToHour(String? t) {
  if (t == null || t.trim().isEmpty) return null;
  final p = t.trim().split(':');
  if (p.isEmpty) return null;
  return int.tryParse(p[0]);
}

/// 1-hour block start hours in `[start, end)` (e.g. 08–12 → 8,9,10,11).
List<int> hourStartsInRange(String? startTime, String? endTime) {
  final sh = parseTimeToHour(startTime);
  final eh = parseTimeToHour(endTime);
  if (sh == null || eh == null || eh <= sh) return [];
  return [for (int h = sh; h < eh; h++) h];
}

int _timeStringToMinutes(String? t) {
  if (t == null || t.trim().isEmpty) return 0;
  final p = t.trim().split(':');
  final h = int.tryParse(p[0]) ?? 0;
  final m = p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0;
  return h * 60 + m;
}

/// Whole hours between API `start_time` and `end_time` (e.g. 08:00–12:00 → 4).
int spanWholeHoursBetween(String? startTime, String? endTime) {
  final sm = _timeStringToMinutes(startTime);
  final em = _timeStringToMinutes(endTime);
  if (em <= sm) return 1;
  final h = ((em - sm) / 60).floor();
  return h < 1 ? 1 : h;
}

String _formatApiClock(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '--:--';
  final p = raw.trim().split(':');
  final h = (p.isNotEmpty ? p[0] : '0').padLeft(2, '0');
  final m = (p.length > 1 ? p[1] : '0').padLeft(2, '0');
  return '$h:$m';
}

/// Single label for the full availability window, e.g. `08:00 – 12:00`.
String availabilityWindowLabel(Availability a) =>
    '${_formatApiClock(a.startTime)} – ${_formatApiClock(a.endTime)}';

/// True when this calendar [day]'s window end is not after "now" (whole window passed).
bool availabilityWindowEndedOnDay(DateTime day, Availability a) {
  if (a.endTime == null || a.endTime!.trim().isEmpty) return false;
  final parts = a.endTime!.trim().split(':');
  final eh = int.tryParse(parts[0]) ?? 0;
  final em = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  final windowEnd = DateTime(day.year, day.month, day.day, eh, em);
  return !windowEnd.isAfter(DateTime.now());
}

/// One chip per API row for that weekday (full window, start hour = API start).
List<BookingHourSlot> windowSlotsForCalendarDate(
  DateTime date,
  List<Availability> all,
) {
  final w = date.weekday;
  final rows = all
      .where(
        (a) =>
            availabilityIsActive(a) &&
            apiDayStringToWeekday(a.dayOfWeek) == w,
      )
      .toList();
  final seen = <String>{};
  final out = <BookingHourSlot>[];
  for (final a in rows) {
    final key =
        '${a.dayOfWeek}_${a.serviceId}_${a.startTime}_${a.endTime}';
    if (!seen.add(key)) continue;
    final sh = parseTimeToHour(a.startTime);
    if (sh == null) continue;
    out.add(BookingHourSlot(
      startHour: sh,
      label: availabilityWindowLabel(a),
      availability: a,
    ));
  }
  out.sort((a, b) => a.startHour.compareTo(b.startHour));
  return out;
}

class BookingHourSlot {
  const BookingHourSlot({
    required this.startHour,
    required this.label,
    required this.availability,
  });

  final int startHour;
  final String label;
  final Availability availability;
}

String _fmtHour(int h) => '${h.toString().padLeft(2, '0')}:00';

List<BookingHourSlot> hourlySlotsForCalendarDate(
  DateTime date,
  List<Availability> all,
) {
  final w = date.weekday;
  final rows = all
      .where(
        (a) =>
            availabilityIsActive(a) &&
            apiDayStringToWeekday(a.dayOfWeek) == w,
      )
      .toList();
  final byHour = <int, Availability>{};
  for (final a in rows) {
    for (final h in hourStartsInRange(a.startTime, a.endTime)) {
      byHour.putIfAbsent(h, () => a);
    }
  }
  final keys = byHour.keys.toList()..sort();
  return keys
      .map((h) => BookingHourSlot(
            startHour: h,
            label: '${_fmtHour(h)} – ${_fmtHour(h + 1)}',
            availability: byHour[h]!,
          ))
      .toList();
}

/// Slot unavailable if its end time is not after “now”.
bool slotEndOnOrBeforeNow(DateTime day, int startHour) {
  final slotEnd = DateTime(day.year, day.month, day.day, startHour + 1);
  return !slotEnd.isAfter(DateTime.now());
}

int firstSelectableDateIndex(List<bool> enabled) {
  if (enabled.isNotEmpty && enabled[0]) return 0;
  final i = enabled.indexWhere((e) => e);
  return i >= 0 ? i : 0;
}

/// `startTimeHour` + `hours` must not extend past availability `end_time`.
bool fitsWithinAvailabilityWindow({
  required int startTimeHour,
  required int hours,
  required String? endTime,
}) {
  final endH = parseTimeToHour(endTime);
  if (endH == null) return true;
  final parts = endTime!.trim().split(':');
  final endM = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  final endMinutes = endH * 60 + endM;
  final startMinutes = startTimeHour * 60;
  return startMinutes + hours * 60 <= endMinutes;
}

List<GetAvailableSlotsByComapny> filterSlotsForSelection(
  List<GetAvailableSlotsByComapny> slots,
  String? serviceName,
  int? serviceId,
) {
  final hasName = serviceName != null && serviceName.trim().isNotEmpty;
  final hasId = serviceId != null;
  if (!hasName && !hasId) return slots;

  if (hasId) {
    final byAvail = slots
        .where(
          (block) =>
              block.availabilities?.any((a) => a.serviceId == serviceId) ??
              false,
        )
        .toList();
    if (byAvail.isNotEmpty) return byAvail;

    final byBlock = slots.where((b) => b.id == serviceId).toList();
    if (byBlock.isNotEmpty) return byBlock;
  }

  if (hasName) {
    final n = serviceName.trim().toLowerCase();
    final byName = slots
        .where(
          (s) => (s.serviceName ?? '').trim().toLowerCase() == n,
        )
        .toList();
    if (byName.isNotEmpty) return byName;
  }

  return [];
}

/// Matching block for the selected service (same rules as [filterSlotsForSelection]).
///
/// When [serviceId] is set, prefer the slot row whose [GetAvailableSlotsByComapny.id]
/// equals that id so pricing and `availabilities` stay on the same API object.
GetAvailableSlotsByComapny? pickPriceBlockForService(
  List<GetAvailableSlotsByComapny> slots,
  String? serviceName,
  int? serviceId,
) {
  final filtered = filterSlotsForSelection(slots, serviceName, serviceId);
  if (filtered.isEmpty) return null;
  if (serviceId != null) {
    final byRowId =
        filtered.where((b) => b.id == serviceId).toList(growable: false);
    if (byRowId.isNotEmpty) return byRowId.first;
  }
  return filtered.first;
}

/// Distinct driver-service rows across all line items (by [DriverServiceOption.id] when set).
List<DriverServiceOption> uniqueDriverServiceOptions(List<ServiceLineItem>? items) {
  if (items == null || items.isEmpty) return const [];
  final byId = <int, DriverServiceOption>{};
  final withoutId = <DriverServiceOption>[];
  for (final item in items) {
    for (final d in item.driverServices ?? const []) {
      final id = d.id;
      if (id != null) {
        byId.putIfAbsent(id, () => d);
      } else {
        withoutId.add(d);
      }
    }
  }
  final out = byId.values.toList()
    ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
  out.addAll(withoutId);
  return out;
}

List<Availability> flattenAvailabilities(
  List<GetAvailableSlotsByComapny> services,
) {
  final out = <Availability>[];
  for (final s in services) {
    final list = s.availabilities;
    if (list != null) {
      out.addAll(list);
    }
  }
  return out;
}

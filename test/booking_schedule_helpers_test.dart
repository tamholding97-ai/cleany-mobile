import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/presentation/view/widgets/booking_schedule_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('apiDayStringToWeekday', () {
    test('maps SATUR and MON', () {
      expect(apiDayStringToWeekday('SATUR'), DateTime.saturday);
      expect(apiDayStringToWeekday('MON'), DateTime.monday);
      expect(apiDayStringToWeekday('SUN'), DateTime.sunday);
    });
  });

  group('hourStartsInRange', () {
    test('08:00–12:00 → four 1h starts', () {
      expect(hourStartsInRange('08:00:00', '12:00:00'), [8, 9, 10, 11]);
    });
  });

  group('spanWholeHoursBetween', () {
    test('08:00–12:00 → 4 whole hours', () {
      expect(spanWholeHoursBetween('08:00:00', '12:00:00'), 4);
    });
    test('returns at least 1 when range invalid', () {
      expect(spanWholeHoursBetween('12:00:00', '08:00:00'), 1);
    });
  });

  group('availabilityWindowLabel', () {
    test('single line for API window', () {
      final a = Availability(
        startTime: '08:00:00',
        endTime: '12:00:00',
      );
      expect(availabilityWindowLabel(a), '08:00 – 12:00');
    });
  });

  group('fitsWithinAvailabilityWindow', () {
    test('respects end time', () {
      expect(
        fitsWithinAvailabilityWindow(
          startTimeHour: 8,
          hours: 4,
          endTime: '12:00:00',
        ),
        true,
      );
      expect(
        fitsWithinAvailabilityWindow(
          startTimeHour: 8,
          hours: 5,
          endTime: '12:00:00',
        ),
        false,
      );
    });
  });
}

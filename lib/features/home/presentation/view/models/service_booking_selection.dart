import 'package:Cleany/features/home/data/models/available_solots_model.dart';

/// Current pick from the schedule UI (date + 1h slot + API window for validation).
class ServiceBookingSelection {
  const ServiceBookingSelection({
    required this.bookingDate,
    required this.startTimeHour,
    required this.slotLabel,
    required this.availability,
  });

  final DateTime bookingDate;
  final int startTimeHour;
  final String slotLabel;
  final Availability availability;
}

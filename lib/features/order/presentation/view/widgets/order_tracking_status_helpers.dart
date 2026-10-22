// Maps API order status strings to UI progress (active card + track screen).

import 'package:get/get.dart';

String normalizeOrderStatus(String? raw) {
  return (raw ?? '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\s-]+'), '_');
}

bool orderStatusIsCancelled(String? status) =>
    normalizeOrderStatus(status) == 'cancelled';

bool orderStatusIsCompleted(String? status) =>
    normalizeOrderStatus(status) == 'completed';

/// Live "In Progress" strip + ETA countdown only when the API reports this status.
/// [pending] / [confirmed] / [on_the_way] stay on scheduled (static) display until then.
bool orderStatusIsInProgressService(String? status) =>
    normalizeOrderStatus(status) == 'in_progress';

/// Track screen vertical timeline: current step 0..4, 5 = all completed, -1 = cancelled.
int trackScreenTimelinePhase(String? status) {
  switch (normalizeOrderStatus(status)) {
    case 'pending':
      return 0;
    case 'confirmed':
      return 1;
    case 'on_the_way':
      return 2;
    case 'in_progress':
      return 3;
    case 'completed':
      return 5;
    case 'cancelled':
      return -1;
    default:
      return 0;
  }
}

String displayOrderStatusLabel(String? status) {
  final s = normalizeOrderStatus(status);
  if (s.isEmpty) return '';
  return s.split('_').map((w) {
    if (w.isEmpty) return w;
    return '${w[0].toUpperCase()}${w.substring(1)}';
  }).join(' ');
}

/// Localized status for banners, headers, and tiles (uses [Translations] keys).
String localizedOrderStatusLabel(String? status) {
  final n = normalizeOrderStatus(status);
  switch (n) {
    case 'pending':
      return 'order_status_pending'.tr;
    case 'confirmed':
      return 'order_status_confirmed'.tr;
    case 'on_the_way':
      return 'order_status_on_the_way'.tr;
    case 'in_progress':
      return 'order_status_in_progress'.tr;
    case 'completed':
      return 'order_status_completed'.tr;
    case 'cancelled':
      return 'order_status_cancelled'.tr;
    case '':
      return '';
    default:
      // Unknown machine codes: show formatted English token (no .tr on API values).
      return displayOrderStatusLabel(status);
  }
}

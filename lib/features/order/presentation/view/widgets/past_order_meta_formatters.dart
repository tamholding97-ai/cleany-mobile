import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

String _dateLocaleTag() =>
    Get.locale?.languageCode == 'ar' ? 'ar' : 'en';

String formatPastOrderMetaDate(Order o) {
  final loc = _dateLocaleTag();
  if (o.bookingDate != null) {
    return DateFormat.yMMMd(loc).format(o.bookingDate!);
  }
  final raw = (o.createdAt ?? '').trim();
  if (raw.isEmpty) return '-';
  try {
    final parsed = DateTime.parse(raw);
    return DateFormat.yMMMd(loc).format(parsed);
  } catch (_) {
    return raw;
  }
}

String pastOrderTimeRange(Order o) {
  final a = (o.startTime ?? '').trim();
  final b = (o.endTime ?? '').trim();
  if (a.isEmpty && b.isEmpty) return '';
  if (a.isNotEmpty && b.isNotEmpty) return '$a - $b';
  return a.isNotEmpty ? a : b;
}

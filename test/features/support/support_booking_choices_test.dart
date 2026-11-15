import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/profile/domain/entities/account_entities.dart';
import 'package:cleany/features/support/presentation/pages/new_ticket_page.dart';
import 'package:flutter_test/flutter_test.dart';

/// A support request's booking chips: active, today's and recently
/// completed visits first; never cancelled ones (QA r4).
void main() {
  final now = DateTime(2026, 11, 15, 12);
  AccountBooking b(String id, String status, DateTime start) => AccountBooking(
    id: id,
    ref: id,
    providerId: 'cleany',
    status: status,
    start: start,
    lines: const [],
    area: const Bilingual('', ''),
  );

  test('order and exclusions', () {
    final list = supportBookingChoices([
      b('far_future', 'confirmed', now.add(const Duration(days: 20))),
      b('cancelled', 'cancelled', now),
      b('old_done', 'completed', now.subtract(const Duration(days: 40))),
      b('done_recent', 'completed', now.subtract(const Duration(days: 3))),
      b('today', 'assigned', DateTime(2026, 11, 15, 16)),
      b('active', 'in_progress', now.subtract(const Duration(hours: 1))),
    ], now);
    expect(list.map((x) => x.id), [
      'active',
      'today',
      'done_recent',
      'far_future',
    ]);
  });
}

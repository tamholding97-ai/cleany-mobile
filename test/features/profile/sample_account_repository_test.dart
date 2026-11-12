import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/features/profile/data/repositories/sample_account_repository.dart';
import 'package:cleany/features/profile/data/repositories/sample_linked_sources.dart';
import 'package:cleany/features/profile/data/sample/sample_account_seed.dart';
import 'package:flutter_test/flutter_test.dart';

String? _code<T>(ApiResult<T> r) =>
    r.when(success: (_) => null, error: (e) => e.errorCode);

void main() {
  final now = DateTime.utc(2026, 11, 9, 9);

  group('account', () {
    late SampleAccountRepository repo;
    setUp(
      () =>
          repo = SampleAccountRepository(clock: () => now, delay: () async {}),
    );

    test('a new password needs the current one and 8 characters', () async {
      Future<String?> change(String current, String next) async =>
          _code(await repo.changePassword(current: current, next: next));
      expect(await change('nope', 'longenough'), 'bad_password');
      expect(await change('cleany123', 'short'), 'validation');
      expect(await change('cleany123', 'newpass99'), isNull);
      expect(await change('cleany123', 'newpass99'), 'bad_password');
    });

    test('deletion completes 30 days on, and can be cancelled', () async {
      final asked = (await repo.requestDeletion()).dataOrNull!;
      expect(asked.deletionDueAt, now.add(const Duration(days: 30)));
      final undone = (await repo.cancelDeletion()).dataOrNull!;
      expect(undone.deletionRequestedAt, isNull);
    });

    test('signing out other devices keeps this one', () async {
      final d = (await repo.signOutOthers()).dataOrNull!;
      expect(d.devices.map((x) => x.id), ['d1']);
    });
  });

  group('sample bookings', () {
    final source = SampleAccountBookings(
      SampleAccountSeed(now),
      delay: () async {},
    );

    test('payments skip the cancelled booking, newest first', () async {
      final list = await source.payments();
      expect(list.where((p) => p.bookingId == 'b_seed3'), isEmpty);
      for (var i = 1; i < list.length; i++) {
        expect(list[i - 1].createdAt.isBefore(list[i].createdAt), isFalse);
      }
    });

    test('totals follow the prototype', () async {
      final list = await source.payments();
      num amount(String id) => list.firstWhere((p) => p.bookingId == id).amount;
      expect(amount('b_seed0'), 100); // 40 x 2 + supplies 20, no discount
      expect(amount('b_seed2'), 520); // 55 x 4 x 2 + supplies 80
      expect(amount('b_seed6'), 610); // two services, one total
      expect(amount('b_seed7'), 446.08); // Lumen's own 12% wins
    });

    test('a review needs a completed booking, once', () async {
      Future<String?> review(String id) async => _code(
        await source.submitReview(id, rating: 5, tags: const [], comment: ''),
      );
      expect(await review('b_seed4'), 'not_completed');
      expect(await review('b_seed0'), 'already_reviewed');
      expect(await review('b_seed2'), isNull);
      expect(await review('b_seed2'), 'already_reviewed');
    });
  });

  test('the default address comes first', () async {
    final list = await SampleSavedAddresses(delay: () async {}).list();
    expect(list.first.isDefault, isTrue);
    expect(list, hasLength(2));
  });
}

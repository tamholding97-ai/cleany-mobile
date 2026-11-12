import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../domain/entities/account_entities.dart';
import '../../domain/repositories/account_repository.dart';
import '../sample/sample_account_seed.dart';

/// The seeded addresses, for tests without the booking feature.
class SampleSavedAddresses implements SavedAddressesSource {
  SampleSavedAddresses({Future<void> Function()? delay})
    : _delay = delay ?? sampleDelay;

  final Future<void> Function() _delay;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<List<SavedAddress>> list() async {
    await _delay();
    return [
      ...SampleAccountSeed.addresses.where((a) => a.isDefault),
      ...SampleAccountSeed.addresses.where((a) => !a.isDefault),
    ];
  }
}

/// The seeded bookings and payments, until the bookings feature's
/// repository is connected. Mirrors `bookings.submitReview`.
class SampleAccountBookings implements AccountBookingsSource {
  SampleAccountBookings(this._seed, {Future<void> Function()? delay})
    : _delay = delay ?? sampleDelay;

  final SampleAccountSeed _seed;
  final Future<void> Function() _delay;

  @override
  Future<List<AccountBooking>> bookings() async {
    await _delay();
    return List.unmodifiable(_seed.bookings);
  }

  @override
  Future<List<AccountPayment>> payments() async {
    await _delay();
    return [...(_seed.payments.where((p) => p.status != 'void'))]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Every payment as one page.
  @override
  Future<ApiResult<Paged<AccountPayment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  }) async {
    final all = page == 1 ? await payments() : const <AccountPayment>[];
    return ApiResult.success(
      Paged(items: all, total: all.length, page: page, hasMore: false),
    );
  }

  @override
  Future<ApiResult<void>> submitReview(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
  }) async {
    await _delay();
    final i = _seed.bookings.indexWhere((b) => b.id == bookingId);
    try {
      if (i < 0) throw sampleError('not_found');
      final b = _seed.bookings[i];
      if (b.status != 'completed') throw sampleError('not_completed');
      if (b.reviewed) throw sampleError('already_reviewed');
      if (rating < 1 || rating > 5) throw sampleValidation({});
      _seed.bookings[i] = b.copyWith(reviewed: true);
      return const ApiResult.success(null);
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }
}

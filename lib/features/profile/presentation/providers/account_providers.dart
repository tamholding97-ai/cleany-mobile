import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/riverpod/pagination_mixin.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/providers/booking_seams.dart';
import '../../../updates/domain/entities/inbox_entities.dart';
import '../../../updates/presentation/providers/inbox_providers.dart';
import '../../data/datasources/account_remote_data_source.dart';
import '../../data/repositories/api_account_repository.dart';
import '../../data/repositories/booking_saved_addresses.dart';
import '../../data/repositories/sample_account_repository.dart';
import '../../data/sample/sample_account_seed.dart';
import '../../domain/entities/account_entities.dart';
import '../../domain/repositories/account_repository.dart';

/// One seed behind the profile, support and updates samples.
final sampleAccountSeedProvider = Provider<SampleAccountSeed>(
  (ref) => SampleAccountSeed(DateTime.now()),
);

/// The API's account (`/notifications/settings`, `/devices`,
/// `/auth/change-password`, `/profile/*`), or the prototype's sample.
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  if (ref.watch(useApiProvider)) {
    return ApiAccountRepository(
      AccountRemoteDataSource(ref.watch(dioClientProvider)),
      ref.watch(storageManagerProvider),
    );
  }
  final auth = ref.watch(authRepositoryProvider);
  return SampleAccountRepository(
    passwords: auth is SamplePasswords ? auth as SamplePasswords : null,
  );
});

/// The booking feature's saved addresses.
final savedAddressesSourceProvider = Provider<SavedAddressesSource>(
  (ref) => BookingSavedAddresses(ref.watch(addressRepositoryProvider)),
);

/// Seam for the bookings feature's bookings and payments.
final accountBookingsSourceProvider = Provider<AccountBookingsSource>((ref) {
  // A new source after each change, so whoever reads it reloads.
  ref.watch(bookingDataProvider);
  return BookingAccountSource(ref);
});

/// `addresses.list()`; empty for a guest.
final savedAddressesProvider = FutureProvider<List<SavedAddress>>((ref) async {
  final signedIn = await ref.watch(authSessionProvider.future);
  if (!signedIn) return const [];
  final source = ref.watch(savedAddressesSourceProvider);
  final changes = source.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return source.list();
});

/// `bookings.list()`; empty for a guest.
final accountBookingsProvider = FutureProvider<List<AccountBooking>>((
  ref,
) async {
  final signedIn = await ref.watch(authSessionProvider.future);
  if (!signedIn) return const [];
  return ref.watch(accountBookingsSourceProvider).bookings();
});

/// `payments.list()`; empty for a guest.
final accountPaymentsProvider = FutureProvider<List<AccountPayment>>((
  ref,
) async {
  final signedIn = await ref.watch(authSessionProvider.future);
  if (!signedIn) return const [];
  return ref.watch(accountBookingsSourceProvider).payments();
});

/// The Payments & receipts list, page by page (`GET /payments`); empty
/// for a guest. One row per booking: a booking already shown on an
/// earlier page isn't repeated.
class PaymentsList extends AsyncNotifier<PaginatedState<AccountPayment>>
    with PaginationMixin<AccountPayment> {
  @override
  Future<PaginatedState<AccountPayment>> build() async {
    final signedIn = await ref.watch(authSessionProvider.future);
    ref.watch(currentUserProvider);
    if (!signedIn) {
      return const PaginatedState(items: [], page: 1, hasMore: false);
    }
    return firstPage();
  }

  @override
  Future<ApiResult<Paged<AccountPayment>>> fetchPage(int page) async {
    final r = await ref
        .read(accountBookingsSourceProvider)
        .paymentsPage(page: page, pageSize: pageSize);
    if (page == 1) return r;
    String key(AccountPayment p) => p.shopOrderId ?? p.bookingId;
    final shown = {
      for (final p in state.value?.items ?? const <AccountPayment>[]) key(p),
    };
    return r.map(
      (p) => Paged(
        items: [
          for (final x in p.items)
            if (!shown.contains(key(x))) x,
        ],
        total: p.total,
        page: p.page,
        hasMore: p.hasMore,
      ),
    );
  }
}

final paymentsListProvider =
    AsyncNotifierProvider<PaymentsList, PaginatedState<AccountPayment>>(
      PaymentsList.new,
    );

/// The prototype's `account`: preferences, devices and the deletion
/// request; null for a guest.
class AccountStore extends AsyncNotifier<AccountData?> {
  AccountRepository get _repo => ref.read(accountRepositoryProvider);

  @override
  FutureOr<AccountData?> build() async {
    final signedIn = await ref.watch(authSessionProvider.future);
    if (!signedIn) return null;
    final r = await ref.read(accountRepositoryProvider).me();
    return r.when(success: (d) => d, error: (e) => throw e);
  }

  ApiResult<AccountData> _apply(ApiResult<AccountData> r) {
    r.when(success: (d) => state = AsyncData(d), error: (_) {});
    return r;
  }

  /// Flips straight away, as `DB.commit` does.
  Future<void> setPrefs(AccountPrefs prefs) async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(prefs: prefs));
    await _repo.setPrefs(prefs);
  }

  Future<ApiResult<void>> changePassword({
    required String current,
    required String next,
  }) => _repo.changePassword(current: current, next: next);

  Future<ApiResult<AccountData>> signOutOthers() async =>
      _apply(await _repo.signOutOthers());

  Future<ApiResult<AccountData>> requestDeletion() async {
    final r = _apply(await _repo.requestDeletion());
    r.when(
      success: (_) => ref
          .read(inboxStoreProvider.notifier)
          .notify(
            AppNotification(
              id: '',
              kind: 'deletion_requested',
              at: DateTime.now(),
            ),
          ),
      error: (_) {},
    );
    return r;
  }

  Future<ApiResult<AccountData>> cancelDeletion() async =>
      _apply(await _repo.cancelDeletion());

  /// One of the API's notification switches: flips straight away, and back
  /// if the server refuses.
  Future<ApiResult<AccountData>> setSwitch(String key, bool enabled) async {
    final current = state.value;
    if (current?.switches case final list?) {
      state = AsyncData(
        current!.copyWith(
          switches: [
            for (final x in list)
              x.key == key ? x.copyWith(enabled: enabled) : x,
          ],
        ),
      );
    }
    final r = await _repo.setSwitch(key, enabled);
    r.when(
      success: (d) => state = AsyncData(d),
      error: (_) {
        if (current != null) state = AsyncData(current);
      },
    );
    return r;
  }

  /// Deletes the account now (API mode), then ends the session here.
  Future<ApiResult<void>> deleteAccount({
    String? password,
    String? reason,
  }) async {
    final r = await _repo.deleteAccount(password: password, reason: reason);
    if (r.isSuccess) {
      await ref
          .read(authSessionProvider.notifier)
          .markLoggedOut(clearSession: false);
    }
    return r;
  }

  Future<ApiResult<ContactCodeSent>> requestContactChange({
    required bool email,
    required String value,
  }) => _repo.requestContactChange(email: email, value: value);

  /// On success the profile everyone shows is fetched again.
  Future<ApiResult<UserEntity>> confirmContactChange({
    required bool email,
    required String value,
    required String code,
  }) async {
    final r = await _repo.confirmContactChange(
      email: email,
      value: value,
      code: code,
    );
    if (r.isSuccess) {
      await ref.read(currentUserProvider.notifier).refreshQuietly();
    }
    return r;
  }

  /// The sign-up email's confirmation again (`POST /profile/email/resend`).
  Future<ApiResult<ContactCodeSent>> resendEmailConfirmation() =>
      _repo.resendEmailConfirmation();

  /// The sign-up email's code: on success the profile everyone shows is
  /// fetched again (`emailVerified: true`).
  Future<ApiResult<UserEntity>> confirmAccountEmail(String code) async {
    final r = await _repo.confirmAccountEmail(code);
    if (r.isSuccess) {
      await ref.read(currentUserProvider.notifier).refreshQuietly();
    }
    return r;
  }
}

final accountStoreProvider = AsyncNotifierProvider<AccountStore, AccountData?>(
  AccountStore.new,
);

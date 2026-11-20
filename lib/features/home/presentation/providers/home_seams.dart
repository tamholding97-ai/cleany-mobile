import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/data/repositories/api_address_repository.dart';

import '../../../updates/presentation/providers/inbox_providers.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/providers/booking_seams.dart';
import '../../domain/entities/upcoming_visit.dart';

/// The customer's next visit for Home's card and the pop-up's "no upcoming
/// booking" rule, or null when there is none (or for a guest). Bookings
/// isn't built yet, so null for now: its feature overrides this provider
/// with `UpcomingVisit` built from `upcoming[0]` of `bookings.list()`.
final upcomingVisitProvider = Provider<UpcomingVisit?>(
  (ref) => nextUpcomingVisit(
    ref.watch(bookingDataProvider),
    ref.read(bookingClockProvider)(),
  ),
);

/// Home's "Your next visit" deck: the upcoming visits, soonest first,
/// at most five (one: the single card).
final upcomingVisitsProvider = Provider<List<UpcomingVisit>>(
  (ref) => upcomingVisits(
    ref.watch(bookingDataProvider),
    ref.read(bookingClockProvider)(),
  ),
);

/// `isNew`'s inverse: has the customer ever made a booking? The bookings
/// feature wires this (it hides the welcome offer).
final hasBookingsProvider = Provider<bool>(
  (ref) => customerHasBookings(ref.watch(bookingDataProvider)),
);

/// `inbox.unread + feed.unseen`, the bell's badge.
final homeUnreadProvider = Provider<int>((ref) => ref.watch(bellCountProvider));

/// The customer's saved addresses, default first. Wired by the feature that
/// owns addresses; empty until then.
class HomeAddresses extends Notifier<List<HomeAddress>> {
  @override
  List<HomeAddress> build() => homeAddressesOf(
    ref,
    ref.watch(bookingAddressesProvider).value ?? const [],
  );

  /// `addresses.setDefault`.
  void select(String id) => ref.read(addressRepositoryProvider).setDefault(id);
}

final homeAddressesProvider =
    NotifierProvider<HomeAddresses, List<HomeAddress>>(HomeAddresses.new);

/// Home opens "Choose your location" by itself while a signed-in customer
/// has no saved address: only once the server's list has really been read
/// (never while it loads, nor offline or after a failed read), and never
/// with the sample data.
final addressPromptProvider = Provider<bool>((ref) {
  if (!ref.watch(useApiProvider)) return false;
  if (ref.watch(currentUserProvider).value == null) return false;
  final list = ref.watch(bookingAddressesProvider).value;
  final repo = ref.watch(addressRepositoryProvider);
  return needsAddressPrompt(
    loaded: repo is ApiAddressRepository && repo.loaded,
    count: list?.length,
  );
});

/// False while a signed-in customer's saved addresses are still being read
/// for the first time: the Home pill waits (a skeleton) instead of saying
/// "Add a new address" to someone who has addresses.
final homeAddressKnownProvider = Provider<bool>((ref) {
  if (!ref.watch(useApiProvider)) return true;
  if (ref.watch(currentUserProvider).value == null) return true;
  final list = ref.watch(bookingAddressesProvider).value;
  final repo = ref.watch(addressRepositoryProvider);
  return addressKnown(
    pending: repo is ApiAddressRepository && repo.pending,
    count: list?.length,
  );
});

/// Known once there's an address, or the first read is over.
bool addressKnown({required bool pending, required int? count}) =>
    (count ?? 0) > 0 || !pending;

/// The rule: read, and empty.
bool needsAddressPrompt({required bool loaded, required int? count}) =>
    loaded && count == 0;

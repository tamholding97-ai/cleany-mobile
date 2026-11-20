import 'dart:async';

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/locale_provider.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../data/datasources/address_remote_data_source.dart';
import '../../data/datasources/booking_remote_data_source.dart';
import '../../data/repositories/api_address_repository.dart';
import '../../data/repositories/api_booking_repository.dart';
import '../../data/repositories/sample_address_repository.dart';
import '../../data/repositories/sample_booking_repository.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_kit.dart';
import '../../domain/repositories/address_repository.dart';
import '../../domain/repositories/booking_repository.dart';

/// The clock the simulated operations and the rules use; tests fix it.
final bookingClockProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);

/// Who's asking: `u_<id>`, or null for a guest.
final bookingCustomerIdProvider = Provider<String? Function()>((ref) {
  return () {
    final id = ref.read(currentUserProvider).value?.id;
    return id == null ? null : 'u_$id';
  };
});

/// The customer's saved addresses. Any feature may use this: the API's
/// (`/addresses`), or the sample's in memory (its seeded ones belong to
/// its own customer only).
final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  if (!ref.watch(appConfigProvider).useSampleData) {
    final api = ApiAddressRepository(
      AddressRemoteDataSource(ref.watch(dioClientProvider)),
      customerId: ref.watch(bookingCustomerIdProvider),
    );
    ref.onDispose(api.dispose);
    return api;
  }
  final repo = SampleAddressRepository(
    customerId: ref.watch(bookingCustomerIdProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// `addresses.list()`, default first; rebuilds on any change and when the
/// customer signs in or out.
final bookingAddressesProvider = StreamProvider<List<SavedAddress>>((
  ref,
) async* {
  ref.watch(currentUserProvider);
  final repo = ref.watch(addressRepositoryProvider);
  yield repo.list();
  await for (final _ in repo.changes) {
    yield repo.list();
  }
});

/// The API's bookings, or the sample's (`SAMPLE_DATA`). Reads the catalogue
/// once, so a language refresh can't throw the customer's bookings away.
final bookingRepositoryProvider = FutureProvider<BookingRepository>((
  ref,
) async {
  final Catalog catalog = await ref.read(catalogProvider.future);
  if (!ref.watch(appConfigProvider).useSampleData) {
    final api = ApiBookingRepository(
      remote: BookingRemoteDataSource(ref.watch(dioClientProvider)),
      catalog: catalog,
      customerId: ref.watch(bookingCustomerIdProvider),
      now: ref.watch(bookingClockProvider),
      // Read per call, as the requests' header is (QA A6).
      language: () =>
          ref.read(localeProvider)?.languageCode ??
          PlatformDispatcher.instance.locale.languageCode,
    );
    ref.onDispose(api.dispose);
    return api;
  }
  final repo = SampleBookingRepository(
    catalog: catalog,
    addresses: ref.watch(addressRepositoryProvider),
    customerId: ref.watch(bookingCustomerIdProvider),
    now: ref.watch(bookingClockProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// Why the bookings can't load (the catalogue or the repository failed,
/// offline at start); null while they load or once they have.
Object? bookingLoadError(WidgetRef ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  final catalog = ref.watch(catalogProvider);
  for (final v in [catalog, repo]) {
    if (v.hasError && !v.isLoading && !v.hasValue) return v.error;
  }
  return null;
}

/// A snapshot handle: a new one after every change to the data, so whoever
/// watches it reads the repository again.
class BookingData {
  const BookingData(this.repo, this.catalog, this.version);

  final BookingRepository repo;
  final Catalog catalog;
  final int version;
}

class BookingDataController extends Notifier<BookingData?> {
  StreamSubscription<void>? _sub;
  var _version = 0;

  @override
  BookingData? build() {
    ref.onDispose(() => _sub?.cancel());
    ref.watch(currentUserProvider);
    final repo = ref.watch(bookingRepositoryProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    _sub?.cancel();
    if (repo == null || catalog == null) return null;
    _sub = repo.changes.listen((_) {
      state = BookingData(repo, catalog, ++_version);
    });
    return BookingData(repo, catalog, ++_version);
  }
}

final bookingDataProvider =
    NotifierProvider<BookingDataController, BookingData?>(
      BookingDataController.new,
    );

/// The form's answers while it's open: every step screen reads the same one
/// (`customer-state.js`'s draft).
class BookingDraft extends ChangeNotifier {
  BookingPayload p = BK.blank();
  String providerId = 'cleany';
  String? addressId;

  /// `saved` once a saved address is chosen (the only kind: the form has
  /// no address fields of its own), null before.
  String? addrMode;
  List<BookingAttachment> attachments = const [];
  String payLater = 'card_on_site';
  String idem = '';
  String? rebookOf;

  void start({
    required BookingPayload payload,
    required String provider,
    String? addressId,
    String payLater = 'card_on_site',
    String? rebookOf,
  }) {
    p = payload;
    providerId = provider;
    this.addressId = addressId;
    addrMode = addressId != null ? 'saved' : null;
    attachments = const [];
    this.payLater = payLater;
    this.rebookOf = rebookOf;
    idem = 'idem_${DateTime.now().microsecondsSinceEpoch}';
    touched = false;
    _changed();
  }

  /// The customer changed an answer (not the form's own filling in):
  /// leaving asks first.
  bool touched = false;

  /// `patch`: change the answers on a copy.
  void patch(void Function(BookingPayload p) fn) {
    final next = clonePayload(p);
    fn(next);
    p = next;
    _changed();
  }

  void setP(String k, Object? v) {
    touched = true;
    patch((x) => BK.set(x, k, v));
  }

  void update(void Function(BookingDraft d) fn) {
    fn(this);
    _changed();
  }

  /// A step page starts the form in `initState`, in the middle of a build;
  /// an older step still underneath hears about it just after.
  void _changed() {
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      notifyListeners();
      return;
    }
    binding.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  var _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final bookingDraftProvider = Provider<BookingDraft>((ref) {
  final d = BookingDraft();
  ref.onDispose(d.dispose);
  return d;
});

/// Builds a form from what the entry point knows (`openForm`).
BookingPayload payloadFor({
  BookingPayload? earlier,
  String? category,
  List<String> types = const [],
  String? date,
  String? window,
}) {
  final p = BK.blank();
  if (earlier != null) {
    final old = clonePayload(earlier);
    for (final k in p.keys.toList()) {
      final was = old[k];
      if (was is Map) {
        p[k] = <String, dynamic>{...(p[k] as Map), ...was};
      }
    }
    final review = (old['review'] as Map?) ?? const {};
    p['schedule'] = <String, dynamic>{'booking_type': 'scheduled'};
    p['review'] = <String, dynamic>{
      'pricing': review['pricing'] == 'quote' ? 'quote' : 'estimate',
      'payment': review['payment'] ?? 'cash',
      'tax_number': review['tax_number'],
      'consent': false,
    };
  }
  if (category != null) {
    (p['service'] as Map)['category'] = category;
    (p['service'] as Map)['types'] = <dynamic>[...types];
  }
  if (date != null) {
    final s = p['schedule'] as Map;
    s['booking_type'] = 'scheduled';
    s['date'] = date;
    s['window'] = window;
  }
  return p;
}

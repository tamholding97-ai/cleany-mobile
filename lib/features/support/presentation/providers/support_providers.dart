import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/api_result.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../updates/domain/entities/inbox_entities.dart';
import '../../../updates/presentation/providers/inbox_providers.dart';
import '../../data/datasources/help_remote_data_source.dart';
import '../../data/repositories/api_help_repository.dart';
import '../../data/repositories/sample_support_repository.dart';
import '../../data/repositories/unavailable_support_repository.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/help_repository.dart';
import '../../domain/repositories/support_repository.dart';

/// Support requests: the sample's, or none against the API (it has no
/// requests yet).
final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  if (ref.watch(useApiProvider)) return UnavailableSupportRepository();
  final repo = SampleSupportRepository(
    ref.watch(sampleAccountSeedProvider),
    ownsBooking: (id) async {
      final list = await ref.read(accountBookingsSourceProvider).bookings();
      return list.any((b) => b.id == id);
    },
    isSampleCustomer: () async =>
        ref.mounted && (await ref.read(currentUserProvider.future))?.id == '1',
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// The prototype's `support`: the member's requests, newest first.
class SupportStore extends AsyncNotifier<List<Ticket>> {
  @override
  FutureOr<List<Ticket>> build() async {
    final signedIn = await ref.watch(authSessionProvider.future);
    if (!signedIn) return const [];
    final repo = ref.watch(supportRepositoryProvider);
    final sub = repo.reviewed.listen(_onReviewed);
    ref.onDispose(sub.cancel);
    final r = await repo.list();
    return r.when(success: (l) => l, error: (e) => throw e);
  }

  void _onReviewed(Ticket t) {
    state = AsyncData([
      for (final x in state.value ?? const <Ticket>[])
        if (x.id == t.id) t else x,
    ]);
    ref
        .read(inboxStoreProvider.notifier)
        .notify(
          AppNotification(
            id: '',
            kind: 'ticket_update',
            at: DateTime.now(),
            ticketId: t.id,
            ref: t.ref,
          ),
        );
  }

  Future<ApiResult<Ticket>> create({
    String? bookingId,
    required String type,
    required String description,
    required List<String> photos,
    required String contactPhone,
  }) async {
    final r = await ref
        .read(supportRepositoryProvider)
        .create(
          bookingId: bookingId,
          type: type,
          description: description,
          photos: photos,
          contactPhone: contactPhone,
        );
    r.when(
      success: (t) {
        state = AsyncData([t, ...?state.value]);
        ref
            .read(inboxStoreProvider.notifier)
            .notify(
              AppNotification(
                id: '',
                kind: 'ticket_created',
                at: t.createdAt,
                ticketId: t.id,
                ref: t.ref,
              ),
            );
      },
      error: (_) {},
    );
    return r;
  }
}

final supportStoreProvider = AsyncNotifierProvider<SupportStore, List<Ticket>>(
  SupportStore.new,
);

/// Help & Support and feedback from the API (`GET /support`,
/// `POST /feedback`). Only read in API mode: the sample's help is the
/// prototype's own FAQ (`faq_data.dart`).
final helpRepositoryProvider = Provider<HelpRepository>(
  (ref) =>
      ApiHelpRepository(HelpRemoteDataSource(ref.watch(dioClientProvider))),
);

/// `GET /support`, in the app's language.
final helpContentProvider = FutureProvider.autoDispose<HelpContent>((
  ref,
) async {
  final r = await ref.watch(helpRepositoryProvider).help();
  return r.when(success: (h) => h, error: (e) => throw e);
});

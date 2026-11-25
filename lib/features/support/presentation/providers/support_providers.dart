import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/utils/i18n.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../data/sample/sample_faq_data.dart';
import '../../data/sample/sample_support_catalog.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/riverpod/pagination_mixin.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../updates/domain/entities/inbox_entities.dart';
import '../../../updates/presentation/providers/inbox_providers.dart';
import '../../data/datasources/help_remote_data_source.dart';
import '../../data/repositories/api_help_repository.dart';
import '../../data/repositories/sample_support_repository.dart';
import '../../data/datasources/support_requests_remote_data_source.dart';
import '../../data/repositories/api_support_repository.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/help_repository.dart';
import '../../domain/repositories/support_repository.dart';

/// Support requests: the API's (`/support-requests`), or the sample's.
final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  if (ref.watch(useApiProvider)) {
    return ApiSupportRepository(
      SupportRequestsRemoteDataSource(ref.watch(dioClientProvider)),
    );
  }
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

/// The prototype's `support`: the member's requests, latest activity
/// first, page by page (`GET /support-requests?page=`).
class SupportStore extends AsyncNotifier<PaginatedState<Ticket>>
    with PaginationMixin<Ticket> {
  static const _none = PaginatedState<Ticket>(
    items: [],
    page: 1,
    hasMore: false,
  );

  @override
  Future<PaginatedState<Ticket>> build() async {
    final signedIn = await ref.watch(authSessionProvider.future);
    if (!signedIn) return _none;
    final repo = ref.watch(supportRepositoryProvider);
    final sub = repo.reviewed.listen(_onReviewed);
    ref.onDispose(sub.cancel);
    return firstPage();
  }

  /// 50 a page (the API's most), as before paging: Profile's count of
  /// open requests and a booking's requests read the loaded ones.
  @override
  int get pageSize => 50;

  @override
  Future<ApiResult<Paged<Ticket>>> fetchPage(int page) =>
      ref.read(supportRepositoryProvider).page(page: page, pageSize: pageSize);

  /// The loaded requests, with [edit] applied.
  void _items(List<Ticket> Function(List<Ticket>) edit) {
    final s = state.value ?? _none;
    state = AsyncData(s.copyWith(items: edit(s.items)));
  }

  void _onReviewed(Ticket t) {
    _items(
      (items) => [
        for (final x in items)
          if (x.id == t.id) t else x,
      ],
    );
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

  /// Writes back to Cleany on a request; the list and the request's page
  /// show it as it is now.
  Future<ApiResult<Ticket>> reply(String id, String body) async {
    final r = await ref.read(supportRepositoryProvider).reply(id, body);
    r.when(
      success: (t) {
        _items(
          (items) => [
            for (final x in items)
              if (x.id == t.id) t else x,
          ],
        );
        ref.invalidate(ticketDetailProvider(id));
      },
      error: (_) {},
    );
    return r;
  }

  Future<ApiResult<Ticket>> create({
    String? bookingId,
    String? shopOrderId,
    required String type,
    required String description,
    required List<String> photos,
    required String contactPhone,
  }) async {
    final r = await ref
        .read(supportRepositoryProvider)
        .create(
          bookingId: bookingId,
          shopOrderId: shopOrderId,
          type: type,
          description: description,
          photos: photos,
          contactPhone: contactPhone,
        );
    r.when(
      success: (t) {
        _items((items) => [t, ...items.where((x) => x.id != t.id)]);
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

final supportStoreProvider =
    AsyncNotifierProvider<SupportStore, PaginatedState<Ticket>>(
      SupportStore.new,
    );

/// One request with its photos and conversation (`GET
/// /support-requests/{id}`); the sample's comes from the list.
final ticketDetailProvider = FutureProvider.autoDispose.family<Ticket?, String>(
  (ref, id) async {
    final signedIn = await ref.watch(authSessionProvider.future);
    if (!signedIn) return null;
    final r = await ref.watch(supportRepositoryProvider).detail(id);
    return r.when(
      success: (t) => t,
      error: (e) => e.errorCode == 'not_found' ? null : throw e,
    );
  },
);

/// Help & Support and feedback from the API (`GET /support`,
/// `POST /feedback`). Only read in API mode: the sample's help is the
/// prototype's own (`data/sample/`), through the providers below.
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

/// The kinds of support request: the API's `requestTypes` (keys sent as
/// they are); the prototype's in sample mode.
final supportRequestTypesProvider =
    FutureProvider.autoDispose<List<SupportRequestType>>((ref) async {
      if (!ref.watch(useApiProvider)) return sampleTicketTypes;
      return (await ref.watch(helpContentProvider.future)).requestTypes;
    });

/// The request, reply and feedback limits: the API's `limits`.
final supportLimitsProvider = FutureProvider.autoDispose<SupportLimits>((
  ref,
) async {
  if (!ref.watch(useApiProvider)) return sampleSupportLimits;
  return (await ref.watch(helpContentProvider.future)).limits;
});

/// Help & Support's questions in their groups (the API's `faqCategories`);
/// ungrouped ones in a group with no name (the page calls it "Help"). Not
/// a family: a key made on every build never finished (QA r5, "No
/// questions yet" with 15 live).
final faqProvider = FutureProvider.autoDispose<List<FaqCategory>>((ref) async {
  const other = Bilingual('', '');
  if (!ref.watch(useApiProvider)) return faqData;
  final help = await ref.watch(helpContentProvider.future);
  FaqItem item(HelpFaq f) =>
      FaqItem(Bilingual(f.question, f.question), Bilingual(f.answer, f.answer));
  final known = {for (final c in help.faqCategories) c.key};
  return [
    for (final c in help.faqCategories)
      if (help.faqs.where((f) => f.category == c.key).toList() case final list
          when list.isNotEmpty)
        FaqCategory(Bilingual(c.name, c.name), [for (final f in list) item(f)]),
    if (help.faqs.where((f) => !known.contains(f.category)).toList()
        case final rest when rest.isNotEmpty)
      FaqCategory(other, [for (final f in rest) item(f)]),
  ];
});

/// A visit review's tags: `/app/config` `values.reviewTags` (with
/// `positive`); the prototype's in sample mode.
final reviewTagsProvider = FutureProvider.autoDispose<List<ReviewTag>>((
  ref,
) async {
  if (!ref.watch(useApiProvider)) return sampleReviewTags;
  final config = await ref.watch(dashboardConfigProvider.future);
  return [
    for (final t in config.valuesOf('reviewTags'))
      if (t['key'] case final String key)
        ReviewTag(
          key,
          Bilingual('${t['name'] ?? key}', '${t['name'] ?? key}'),
          positive: t['positive'] != false,
        ),
  ];
});

/// Cleany's office in sample mode (the prototype's `CONFIG.support`); the
/// API's contact comes with [helpContentProvider].
final sampleOfficeProvider =
    Provider<({String phone, String email, Bilingual address})?>(
      (ref) => ref.watch(useApiProvider)
          ? null
          : (
              phone: SupportConfig.phone,
              email: SupportConfig.email,
              address: SupportConfig.address,
            ),
    );

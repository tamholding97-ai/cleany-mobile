import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/riverpod/pagination_mixin.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/presentation/providers/booking_providers.dart';

/// The Bookings tabs (`upcoming`, `active`, `past`), page by page
/// (`GET /bookings?tab=`). Page 1 again when the customer changes or the
/// repository's [BookingRepository.revision] moves on (a booking made, an
/// action taken, a status moved to another tab); otherwise the pages
/// already in stay, and rows show their freshest copy through
/// `repo.peek`.
class BookingsTabList extends AsyncNotifier<PaginatedState<Booking>>
    with PaginationMixin<Booking> {
  BookingsTabList(this.tab);

  final String tab;

  @override
  Future<PaginatedState<Booking>> build() async {
    ref.watch(currentUserProvider);
    await ref.watch(bookingRepositoryProvider.future);
    ref.watch(bookingDataProvider.select((d) => d?.repo.revision));
    return firstPage();
  }

  @override
  Future<ApiResult<Paged<Booking>>> fetchPage(int page) async {
    final repo = await ref.read(bookingRepositoryProvider.future);
    return repo.tabPage(tab, page: page, pageSize: pageSize);
  }
}

final bookingsTabProvider =
    AsyncNotifierProvider.family<
      BookingsTabList,
      PaginatedState<Booking>,
      String
    >(BookingsTabList.new);

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../catalog/domain/entities/kit_entities.dart';
import '../../../catalog/presentation/booking_start.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/services/next_free_times_policy.dart';
import '../../../../core/widgets/sheets.dart';
import '../widgets/next_free_times_sheet.dart';
import 'home_seams.dart';

/// `maybeNextFreeTimes`: runs the dashboard's rules, then shows the sheet.
class NextFreeTimesController {
  NextFreeTimesController(this.ref);

  final Ref ref;
  bool _shownThisSession = false;

  /// Skipped silently if anything needed isn't there yet.
  Future<void> maybeShow(BuildContext context) async {
    final config = await ref.read(dashboardConfigProvider.future);
    // Who's here and their bookings can arrive after Home does; asked too
    // early, a member with a visit booked looks like they have none.
    try {
      await ref.read(currentUserProvider.future);
      await ref.read(bookingRepositoryProvider.future);
    } catch (_) {
      return;
    }
    if (!context.mounted) return;
    // Not right after signing in: on a later Home open (owner, QA r2).
    if (ref.read(authSessionProvider.notifier).signedInThisRun) return;
    final activity = ref.read(catalogActivityProvider);
    final def = config.defaultCategory;
    final target = decideNextFreeTimes(
      fallback: def == null ? null : FreeTimesTarget(def, config.defaultType),
      config: config.nextAvailable,
      activity: activity,
      now: ref.read(activityClockProvider)(),
      hasUpcoming: ref.read(upcomingVisitProvider) != null,
      shownThisSession: _shownThisSession,
      sheetOpen: isSheetOpen(context),
    );
    if (target == null) return;
    final result = await ref
        .read(getNextWindowsUseCaseProvider)
        .call(
          category: target.category,
          type: target.type,
          aheadDays: config.nextAvailable.aheadDays,
          max: config.nextAvailable.max,
        );
    _shownThisSession = true;
    final slots = result.dataOrNull ?? const <FreeWindow>[];
    if (slots.isEmpty) {
      ref.read(catalogActivityProvider.notifier).handled();
      return;
    }
    final catalog = await ref.read(catalogProvider.future);
    if (!context.mounted) return;
    ref.read(catalogActivityProvider.notifier).shown();
    final slot = await showSheet<FreeWindow>(
      context,
      label: nextFreeTimesLabel(context),
      builder: (context, close) => NextFreeTimesSheet(
        catalog: catalog,
        slots: slots,
        aheadDays: config.nextAvailable.aheadDays,
        onClose: () => close(),
        onBook: (x) => close(x),
      ),
    );
    if (slot != null && context.mounted) {
      startBooking(
        context,
        category: slot.category,
        types: [slot.type],
        date: slot.day,
        window: slot.window,
      );
    }
  }
}

final nextFreeTimesControllerProvider = Provider<NextFreeTimesController>(
  NextFreeTimesController.new,
);

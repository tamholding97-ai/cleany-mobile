import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/offline_recovery.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/screen.dart';
import '../../../booking/presentation/providers/booking_providers.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/skeletons.dart';

/// A `BookingCard`: its 72 × 88 picture, the visit's lines and the
/// footer under a divider.
class SkeletonBookingCard extends StatelessWidget {
  const SkeletonBookingCard({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonSurface(
    radius: 22,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Skeleton(width: 72, height: 88, radius: 16),
              Gaps.x14,
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Skeleton(width: 84, height: 20, radius: Radii.pill),
                      Gaps.y10,
                      SkeletonLines(lines: 3, height: 12, first: 0.8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Row(
            children: [
              Skeleton(width: 96, height: 12, radius: 6),
              Spacer(),
              Skeleton(width: 60, height: 14, radius: 7),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The Bookings tab's list while the bookings load: the tabs, then cards.
class BookingsListSkeleton extends StatelessWidget {
  const BookingsListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Gaps.y14,
        SkeletonSeg(),
        Gaps.y18,
        SkeletonList(count: 3, gap: 12, item: SkeletonBookingCard()),
      ],
    ),
  );
}

/// A booking's page (detail, receipt, moving it) while it's read: the
/// visit's picture and name, then its rows.
class BookingDetailSkeleton extends ConsumerWidget {
  const BookingDetailSkeleton({super.key, this.title});

  /// The nav bar's title, when the page always shows one.
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The bookings couldn't load (offline): the shared error with Retry.
    final failed = bookingLoadError(ref);
    if (failed != null) {
      return Screen(
        children: [
          AppNavBar(title: title, titleAlways: title != null),
          AppScroll(
            onRefresh: () => pullOnline(context),
            children: [LoadFailed(error: failed)],
          ),
        ],
      );
    }
    return _skeleton();
  }

  Widget _skeleton() => PageSkeleton(
    navTitle: title,
    largeTitle: false,
    children: const [
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 4, kGutter, 0),
        child: Row(
          children: [
            Skeleton(width: 84, height: 84, radius: 22),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.8,
                    child: Skeleton(height: 24, radius: 8),
                  ),
                  Gaps.y10,
                  Skeleton(width: 90, height: 22, radius: Radii.pill),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 22, kGutter, 0),
        child: SkeletonGroup(rows: 4),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
        child: SkeletonGroup(rows: 2, leading: 0, trail: true),
      ),
    ],
  );
}

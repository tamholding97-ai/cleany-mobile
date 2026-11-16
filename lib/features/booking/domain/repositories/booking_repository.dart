import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../entities/booking_entities.dart';
import '../kit/booking_kit.dart';

/// The booking form, bookings, quotations and payments.
///
/// Reads are synchronous, as the prototype's are: the running price and the
/// open times change with every tap. Everything that changes data is
/// asynchronous and returns an [ApiResult].
abstract class BookingRepository {
  /// Fires after any change, including the simulated progress.
  Stream<void> get changes;

  /// Card payments in the app (online at the estimate, a due payment, a
  /// quotation paid online). False where the backend has no card gateway:
  /// those choices are hidden.
  bool get supportsOnlinePayment;

  /// Rating a completed visit. False where the backend has no reviews.
  bool get supportsReviews;

  /// Loads the bookings again (pull to refresh); a no-op in memory.
  Future<void> refresh();

  // ---- reading ----
  /// False until the first read of the bookings is in (always true in
  /// memory): until then [list] is empty only because it isn't known yet.
  bool get loaded;

  /// Whether booking [id] is still on its way (not yet in, and being
  /// read): [get] is null for that, not because there's no such booking.
  bool reading(String id);

  /// Whether the free times for this visit are still on their way: the
  /// days and windows read as taken until they arrive.
  bool availabilityPending(BookingPayload p, String providerId);

  /// The visit is longer than one visit with this company can be (the
  /// server prices it as a quotation, `quote: big`, or over the catalogue's
  /// `maxVisitHours`, C153): no free times are asked for it.
  bool visitTooLong(BookingPayload p, String providerId);

  /// [availabilityPending] for moving booking [id].
  bool bookingAvailabilityPending(String id);

  List<Booking> list();

  /// Bumped when the bookings change in a way a paged list can't follow
  /// row by row: one made, an action taken, a status moved on, another
  /// customer. The Bookings tabs read page 1 again on it.
  int get revision;

  /// One page of a Bookings tab (`upcoming`, `active`, `past`): upcoming
  /// and active soonest first, past newest first. Empty for a guest.
  Future<ApiResult<Paged<Booking>>> tabPage(
    String tab, {
    int page = 1,
    int pageSize = 20,
  });

  /// Booking [id] as last read, without reading it again (a list's row
  /// shows the freshest copy this way).
  Booking? peek(String id);

  /// The request's photos and videos that didn't go up after it was sent
  /// (empty with the sample).
  List<FailedUpload> failedUploads(String id);

  /// Sends the retryable [failedUploads] again (allowed until the work
  /// starts); answers how many still failed.
  Future<ApiResult<int>> retryUploads(
    String id, {
    void Function(int index, int count, double progress)? onUpload,
  });

  /// Reads one booking again now (pull to refresh on its page), past any
  /// cache.
  Future<void> reload(String id);

  /// Why the last read of [id] failed, when it isn't known at all (offline,
  /// a server error): the page shows it with Retry instead of "not found".
  AppException? detailError(String id);

  /// How many bookings each tab has (`upcoming`, `active`, `past`), for
  /// the tab badges: the server's `counts`; null until a page is read.
  Map<String, int>? get tabCounts;

  /// One page of the customer's payments, newest first.
  Future<ApiResult<Paged<Payment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  });

  Booking? get(String id);
  Payment? payment(Booking b);
  Payment? paymentById(String id);
  Booking? bookingOfPayment(Payment p);

  /// What the customer can still pay in the app, or null.
  Payment? dueFor(Booking b);
  BookingReview? reviewOf(Booking b);
  List<TeamMember> teamOf(Booking b);

  /// Is this company's team for the visit in the app?
  bool appTeam(Booking b);
  CancelQuote cancelQuote(Booking b);
  RescheduleRule rescheduleRule(Booking b);

  /// `upcoming`, `active` or `past`.
  String tabOf(Booking b);

  // ---- the form ----
  FormPrice price(
    BookingPayload p,
    String providerId, {
    String? day,
    String? window,
  });
  List<WindowInfo> windows(BookingPayload p, String day, String providerId);
  List<DayInfo> days(BookingPayload p, String providerId);
  EarliestWindowInfo? earliest(BookingPayload p, String providerId);

  /// The times of day a booking can move to, and the days that have one.
  List<WindowInfo> bookingWindows(String id, String day);
  List<DayInfo> bookingDays(String id);

  /// Online payment at the estimate: price it before the card is taken.
  Future<ApiResult<FormCheckout>> checkout(BookingPayload p, String providerId);

  /// Authorize the card, then have the server verify it with the provider.
  Future<ApiResult<void>> payOnline(String checkoutId, CardDetails card);
  Future<ApiResult<void>> verifyPayment(String checkoutId);

  /// Returns the booking's id.
  Future<ApiResult<String>> submit(BookingPayload p, SubmitOptions options);

  // ---- a booking ----
  /// After the initial quotation: approve the free site visit, or decline
  /// it (the request closes).
  Future<ApiResult<void>> approveVisit(String id);
  Future<ApiResult<void>> declineVisit(String id, String reason);
  Future<ApiResult<void>> acceptQuote(String id, {CardDetails? card});
  Future<ApiResult<void>> declineQuote(String id, String reason);
  Future<ApiResult<void>> requestCancel(String id, String reason, String note);
  Future<ApiResult<void>> rescheduleWindow(
    String id, {
    required String date,
    required String window,
  });
  Future<ApiResult<void>> payDue(String id, CardDetails card);
  Future<ApiResult<void>> submitReview(
    String id, {
    required int rating,
    List<String> tags,
    String comment,
  });
}

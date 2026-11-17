import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/paged.dart';

typedef Json = Map<String, dynamic>;

/// A page of `GET /bookings` with the server's `counts` per tab
/// (`{upcoming, active, past}`) for the tab badges.
class BookingsPaged extends Paged<Json> {
  const BookingsPaged({
    required super.items,
    required super.total,
    required super.page,
    required super.hasMore,
    this.counts = const {},
  });

  final Map<String, int> counts;
}

/// The booking form's server side (`/estimate`, `/availability`,
/// `POST /bookings`) and the customer's bookings (`/bookings/...`). Raw
/// JSON: `ApiBookingRepository` maps it onto the app's entities.
class BookingRemoteDataSource {
  BookingRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  static Json _obj(dynamic json) => json as Json;

  static final _public = Options(extra: {'skipAuth': true});

  /// The price of a visit with one company. Sign-in optional (the token
  /// gets the first-booking discount).
  Future<Json> estimate(Json body) => _dioClient.unwrap(
    // A price read as the form changes: its failure shows in the price
    // bar, never as a toast.
    () => _dioClient.post(
      ApiEndpoints.estimate,
      data: body,
      options: DioClient.silent(),
    ),
    fromJson: _obj,
  );

  /// `days` with their `windows`, and `next`. [companyId] null is Cleany.
  Future<Json> availability({
    String? companyId,
    required List<String> types,
    num? hours,
    int? teamSize,
    String? from,
    int? days,
    String? bookingType,
  }) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.availability,
      queryParameters: {
        // `immediate`: no morning `promo` (it's for Scheduled visits, C127).
        'bookingType': ?bookingType,
        'company': ?companyId,
        if (types.isNotEmpty) 'types': types.join(','),
        'hours': ?hours,
        'teamSize': ?teamSize,
        'from': ?from,
        'days': ?days,
      },
      options: _public,
    ),
    fromJson: _obj,
  );

  /// Sends the booking form: `id`, `ref`, `status`, `total`...
  Future<Json> create(Json body) => _dioClient.unwrap(
    () => _dioClient.post(ApiEndpoints.bookings, data: body),
    fromJson: _obj,
  );

  /// One page of the signed-in customer's bookings; [tab] (`upcoming`,
  /// `active`, `past`) and [sort] (`newest`, `oldest`, `date`) as the API
  /// takes them.
  Future<Paged<Json>> page({
    int page = 1,
    int pageSize = 50,
    String? tab,
    String? sort,
  }) async {
    Map<String, dynamic>? body;
    final rows = await _dioClient.unwrapPaged(() async {
      final r = await _dioClient.get(
        ApiEndpoints.bookings,
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          'tab': ?tab,
          'sort': ?sort,
        },
      );
      if (r.data is Map<String, dynamic>) body = r.data as Map<String, dynamic>;
      return r;
    }, item: (json) => json);
    final data = body?['data'];
    final raw = data is Map ? data['counts'] : null;
    return BookingsPaged(
      items: rows.items,
      total: rows.total,
      page: rows.page,
      hasMore: rows.hasMore,
      counts: {
        if (raw is Map)
          for (final e in raw.entries) '${e.key}': ?int.tryParse('${e.value}'),
      },
    );
  }

  /// Uploads one or more photos and videos to a booking just sent
  /// (`multipart/form-data`, field `files`): answers the booking's
  /// `files[]`. [onProgress] gets the bytes sent and the total.
  Future<List<Json>> uploadFiles(
    String id,
    List<MultipartFile> files, {
    void Function(int sent, int total)? onProgress,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      ApiEndpoints.bookingFiles(id),
      data: FormData.fromMap({'files': files}),
      onSendProgress: onProgress,
    ),
    fromJson: (json) => [
      for (final f in switch (json) {
        final List<dynamic> l => l,
        final Map<dynamic, dynamic> m => (m['files'] as List?) ?? const [],
        _ => const [],
      })
        if (f is Map) f.cast<String, dynamic>(),
    ],
  );

  /// `booking`, `quotes`, `siteVisit`, `can`...
  Future<Json> detail(String id) => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.booking(id)),
    fromJson: _obj,
  );

  /// `reschedule` and `cancel`: what the customer can do now.
  Future<Json> policy(String id) => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.bookingPolicy(id)),
    fromJson: _obj,
  );

  Future<Json> _post(String path, [Json body = const {}]) => _dioClient.unwrap(
    () => _dioClient.post(path, data: body),
    fromJson: _obj,
  );

  Future<Json> approveVisit(String id) =>
      _post(ApiEndpoints.bookingVisitApprove(id));

  Future<Json> declineVisit(String id, String reason) => _post(
    ApiEndpoints.bookingVisitDecline(id),
    {if (reason.isNotEmpty) 'reason': reason},
  );

  Future<Json> acceptQuote(String id) =>
      _post(ApiEndpoints.bookingQuoteAccept(id));

  Future<Json> declineQuote(String id, String reason) => _post(
    ApiEndpoints.bookingQuoteDecline(id),
    {if (reason.isNotEmpty) 'reason': reason},
  );

  Future<Json> reschedule(
    String id, {
    required String date,
    required String window,
  }) => _post(ApiEndpoints.bookingReschedule(id), {
    'date': date,
    'window': window,
  });

  Future<Json> cancelRequest(
    String id, {
    required String reason,
    String note = '',
  }) => _post(ApiEndpoints.bookingCancelRequest(id), {
    'reason': reason,
    if (note.isNotEmpty) 'note': note,
  });

  /// Rate a completed visit: `{rating, tags, comment}`; answers `review`
  /// and `can`.
  Future<Json> review(
    String id, {
    required int rating,
    List<String> tags = const [],
    String comment = '',
  }) => _post(ApiEndpoints.bookingReview(id), {
    'rating': rating,
    if (tags.isNotEmpty) 'tags': tags,
    if (comment.trim().isNotEmpty) 'comment': comment.trim(),
  });

  /// The receipt (`number`, `lines`, `money`, `payments`); fails with
  /// `NO_RECEIPT_YET` until the visit is completed or paid.
  Future<Json> receipt(String id) => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.bookingReceipt(id)),
    fromJson: _obj,
  );

  /// A page of the customer's payments, newest first.
  Future<Paged<Json>> payments({int page = 1, int pageSize = 50}) =>
      _dioClient.unwrapPaged(
        () => _dioClient.get(
          ApiEndpoints.payments,
          queryParameters: {'page': page, 'pageSize': pageSize},
        ),
        item: (json) => json,
      );
}

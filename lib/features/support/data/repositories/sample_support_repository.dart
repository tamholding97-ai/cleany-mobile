import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../auth/data/repositories/sample_auth_repository.dart';
import '../../../profile/data/sample/sample_account_seed.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/support_repository.dart';

/// Mirrors the prototype's `support` and its `ticket_review` job.
class SampleSupportRepository implements SupportRepository {
  SampleSupportRepository(
    SampleAccountSeed seed, {
    required Future<bool> Function(String bookingId) ownsBooking,
    DateTime Function()? clock,
    Future<void> Function()? delay,
    this.reviewAfter = const Duration(seconds: 12),
    Future<bool> Function()? isSampleCustomer,
  }) : _isSampleCustomer = isSampleCustomer ?? (() async => true),
       _owns = ownsBooking,
       _now = clock ?? DateTime.now,
       _delay = delay ?? sampleDelay {
    final end = seed.b0End;
    _tickets.add(
      Ticket(
        id: 't_seed0',
        ref: 'SR-1036',
        bookingId: 'b_seed0',
        type: 'quality',
        description: "The balcony glass wasn't cleaned.",
        status: 'resolved',
        createdAt: end.add(const Duration(hours: 5)),
        history: [
          TicketStep(status: 'open', at: end.add(const Duration(hours: 5))),
          TicketStep(
            status: 'in_review',
            at: end.add(const Duration(hours: 6)),
          ),
          TicketStep(
            status: 'resolved',
            at: end.add(const Duration(hours: 22)),
            note: 'resolved_reclean',
          ),
        ],
      ),
    );
  }

  final Future<bool> Function(String) _owns;
  final DateTime Function() _now;
  final Future<void> Function() _delay;
  final Duration reviewAfter;

  final Future<bool> Function() _isSampleCustomer;
  final _tickets = <Ticket>[];
  final _reviewed = StreamController<Ticket>.broadcast();
  final _timers = <Timer>[];
  int _seq = 1041;
  int _id = 1;

  @override
  Stream<Ticket> get reviewed => _reviewed.stream;

  @override
  bool get supportsReplies => false;

  @override
  Future<ApiResult<Ticket>> detail(String id) async {
    final t = _tickets.where((x) => x.id == id).firstOrNull;
    return t == null
        ? ApiResult.error(sampleError('not_found'))
        : ApiResult.success(t);
  }

  @override
  Future<ApiResult<Ticket>> reply(String id, String body) async =>
      ApiResult.error(sampleError('unsupported'));

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _reviewed.close();
  }

  @override
  Future<ApiResult<Paged<Ticket>>> page({
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay();
    final own = await _isSampleCustomer();
    // Everything as one page; the seeded request is Noor's.
    final all = page == 1
        ? ([
            for (final t in _tickets)
              if (t.id != 't_seed0' || own) t,
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        : const <Ticket>[];
    return ApiResult.success(
      Paged(items: all, total: all.length, page: page, hasMore: false),
    );
  }

  @override
  Future<ApiResult<Ticket>> create({
    String? bookingId,
    String? shopOrderId,
    required String? type,
    required String description,
    List<String> photos = const [],
    String? contactPhone,
  }) async {
    await _delay();
    try {
      final desc = description.trim();
      if (type == null || type.isEmpty) {
        throw sampleValidation({'type': 'type'});
      }
      if (desc.length < 10) throw sampleValidation({'description': 'short'});
      if (bookingId != null && !await _owns(bookingId)) {
        throw sampleError('not_found');
      }
      final phone = contactPhone == null
          ? null
          : SampleAuthRepository.normPhone(contactPhone);
      if (contactPhone != null && phone == null) {
        throw sampleValidation({'contactPhone': 'phone'});
      }
      final at = _now();
      final t = Ticket(
        id: 't_${_id++}',
        ref: 'SR-${_seq++}',
        bookingId: bookingId,
        type: type,
        description: desc,
        photos: photos.take(4).toList(growable: false),
        contactPhone: phone,
        status: 'open',
        createdAt: at,
        history: [TicketStep(status: 'open', at: at)],
      );
      _tickets.add(t);
      _timers.add(Timer(reviewAfter, () => _review(t.id)));
      return ApiResult.success(t);
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }

  void _review(String id) {
    final i = _tickets.indexWhere((x) => x.id == id);
    if (i < 0 || _tickets[i].status != 'open') return;
    final t = _tickets[i];
    final next = t.copyWith(
      status: 'in_review',
      history: [
        ...t.history,
        TicketStep(status: 'in_review', at: _now(), note: 'reviewing'),
      ],
    );
    _tickets[i] = next;
    if (!_reviewed.isClosed) _reviewed.add(next);
  }
}

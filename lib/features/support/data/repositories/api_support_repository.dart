import '../../../../core/utils/qatar_phone.dart';

import 'dart:async';
import 'dart:io';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/support_requests_remote_data_source.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

DateTime? _time(Object? v) => DateTime.tryParse('${v ?? ''}');

String _status(Object? s) => switch ('${s ?? 'open'}') {
  'in_review' || 'reviewing' || 'in_progress' => 'in_review',
  'resolved' || 'closed' => 'resolved',
  _ => 'open',
};

/// A request from `GET /support-requests` (a row) or `/{id}` (with its
/// photos and messages). [photos] are the photos already on this device.
Ticket ticketFromJson(Map<String, dynamic> j, {List<String>? photos}) {
  final created =
      _time(j['createdAt']) ??
      _time(j['updatedAt']) ??
      DateTime.fromMillisecondsSinceEpoch(0);
  final status = _status(j['status']);
  final history = <TicketStep>[TicketStep(status: 'open', at: created)];
  final messages = <TicketMessage>[];
  for (final m in _list(j['messages'])) {
    final x = _map(m);
    final at = _time(x['createdAt']) ?? created;
    if ('${x['kind'] ?? 'message'}' == 'status') {
      final st = _status(x['status'] ?? x['to'] ?? x['body']);
      if (st != 'open' || history.length > 1) {
        history.add(TicketStep(status: st, at: at));
      }
      continue;
    }
    final body = _str(x['body']);
    if (body == null) continue;
    messages.add(
      // `from: "you" | "cleany"` (the guide); older answers say customer
      // or member (QA r5: the customer's own reply showed as Cleany's).
      TicketMessage(
        fromCleany: !const {
          'you',
          'customer',
          'member',
          'user',
        }.contains('${x['from'] ?? ''}'.toLowerCase()),
        body: body,
        at: at,
      ),
    );
  }
  // A status the conversation didn't record still shows as reached.
  if (!history.any((h) => h.status == status)) {
    history.add(
      TicketStep(status: status, at: _time(j['updatedAt']) ?? created),
    );
  }
  final booking = j['booking'];
  final shop = j['shopOrder'] is Map
      ? (j['shopOrder'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};
  return Ticket(
    id: '${j['id']}',
    ref: '${j['ref'] ?? ''}',
    bookingId: booking is Map
        ? _str(booking['id'])
        : _str(j['bookingId']) ?? _str(booking),
    shopOrderId: _str(shop['id']) ?? _str(j['shopOrderId']),
    shopOrderRef: _str(shop['ref']),
    type: _str(j['type']) ?? '',
    description: '${j['description'] ?? ''}',
    photos: photos ?? const [],
    // Shown as +974 5512 3456.
    contactPhone: _str(j['contactPhone']) == null
        ? null
        : normQatarMobile(j['contactPhone']) ?? _str(j['contactPhone']),
    status: status,
    createdAt: created,
    history: history,
    messages: messages,
    hasReply: j['hasReply'] == true,
  );
}

/// Support requests against the API (`/support-requests`). The photos
/// need the Bearer token, so they're read once into this device's
/// temporary folder and shown from there.
class ApiSupportRepository implements SupportRepository {
  ApiSupportRepository(this._remote);

  final SupportRequestsRemoteDataSource _remote;
  final _photoPaths = <String, String>{};

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      final c = e.errorCode;
      if (c == null || c != c.toUpperCase() || e is ValidationException) {
        return ApiResult.error(e);
      }
      return ApiResult.error(
        BadRequestException(
          e.message,
          errorCode: switch (c) {
            'REQUEST_NOT_FOUND' || 'BOOKING_NOT_FOUND' => 'not_found',
            _ => c.toLowerCase(),
          },
        ),
      );
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  bool get supportsReplies => true;

  @override
  Stream<Ticket> get reviewed => const Stream.empty();

  @override
  Future<ApiResult<Paged<Ticket>>> page({int page = 1, int pageSize = 20}) =>
      _guard(() async {
        final p = await _remote.list(page: page, pageSize: pageSize);
        return Paged(
          items: [for (final r in p.items) ticketFromJson(r)],
          total: p.total,
          page: p.page,
          hasMore: p.hasMore,
        );
      });

  Future<List<String>> _photos(String id, Map<String, dynamic> j) async {
    final out = <String>[];
    for (final p in _list(j['photos'])) {
      final photoId = _str(_map(p)['id']);
      if (photoId == null) continue;
      final key = '$id/$photoId';
      var path = _photoPaths[key];
      if (path == null || !File(path).existsSync()) {
        try {
          final bytes = await _remote.photo(id, photoId);
          if (bytes.isEmpty) continue;
          final dir = await Directory.systemTemp.createTemp('sr_');
          final file = File('${dir.path}/$photoId.webp');
          await file.writeAsBytes(bytes);
          path = _photoPaths[key] = file.path;
        } on Object {
          continue;
        }
      }
      out.add(path);
    }
    return out;
  }

  @override
  Future<ApiResult<Ticket>> detail(String id) => _guard(() async {
    final j = await _remote.detail(id);
    return ticketFromJson({'id': id, ...j}, photos: await _photos(id, j));
  });

  @override
  Future<ApiResult<Ticket>> create({
    String? bookingId,
    String? shopOrderId,
    required String? type,
    required String description,
    List<String> photos = const [],
    String? contactPhone,
  }) => _guard(() async {
    final digits = (contactPhone ?? '').replaceAll(RegExp(r'\D'), '');
    final j = await _remote.create(
      type: type ?? '',
      description: description.trim(),
      bookingId: bookingId,
      shopOrderId: shopOrderId,
      contactPhone: digits.isEmpty
          ? null
          : digits.length == 8
          ? '+974$digits'
          : '+$digits',
      photos: photos,
    );
    // The reply is short (id, ref, status, photos): the rest is what was
    // sent.
    return ticketFromJson({
      'type': type ?? '',
      'description': description.trim(),
      'bookingId': bookingId,
      'shopOrderId': shopOrderId,
      'contactPhone': contactPhone,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      ...j,
    }, photos: photos.take(4).toList());
  });

  @override
  Future<ApiResult<Ticket>> reply(String id, String body) => _guard(() async {
    await _remote.message(id, body.trim());
    final j = await _remote.detail(id);
    return ticketFromJson({'id': id, ...j}, photos: await _photos(id, j));
  });
}

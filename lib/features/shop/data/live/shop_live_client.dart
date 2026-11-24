import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';

/// `order { id, ref, status, at }`: one of the customer's orders moved on.
typedef LiveOrderEvent = ({String id, String? status});

/// `position { lat, lng, heading, speedKmh, at, orders: [{ id, km, etaMin,
/// eta }] }`: where the driver of a delivery under way is.
typedef LivePosition = ({
  GeoPoint at,
  List<({String id, num? km, int? etaMin, DateTime? eta})> orders,
});

/// The few things the client needs from a Socket.IO connection; a fake
/// one in tests.
abstract interface class LiveSocket {
  void on(String event, void Function(dynamic data) handler);
  void connect();
  void dispose();
}

/// Opens a socket to [url] / [path]; [auth] is asked on every
/// (re)connection for `{ticket}`.
typedef LiveSocketFactory = LiveSocket Function({
  required String url,
  required String path,
  required void Function(void Function(Map<String, dynamic>) send) auth,
});

/// socket.io-client (v4 protocol): websocket, reconnecting with backoff.
LiveSocket ioLiveSocket({
  required String url,
  required String path,
  required void Function(void Function(Map<String, dynamic>) send) auth,
}) => _IoSocket(
  io.io(
    url,
    io.OptionBuilder()
        .setPath(path)
        .setTransports(['websocket'])
        .disableAutoConnect()
        .enableReconnection()
        .setReconnectionDelay(1000)
        .setReconnectionDelayMax(30000)
        .setAuthFn((cb) => auth((m) => cb(m)))
        .build(),
  ),
);

class _IoSocket implements LiveSocket {
  _IoSocket(this._s);

  final io.Socket _s;

  @override
  void on(String event, void Function(dynamic data) handler) =>
      _s.on(event, handler);

  @override
  void connect() => _s.connect();

  @override
  void dispose() {
    _s.clearListeners();
    _s.dispose();
  }
}

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

num? _num(Object? v) => v is num ? v : num.tryParse('${v ?? ''}');

/// The live updates of the customer's Shop orders (`GET /shop/live` →
/// Socket.IO). Each (re)connection asks for a new ticket. When the
/// server's live service is off (`LIVE_OFF`) [start] answers false and
/// the caller polls instead.
class ShopLiveClient {
  ShopLiveClient(this._repo, {LiveSocketFactory? socket})
    : _factory = socket ?? ioLiveSocket;

  final ShopRepository _repo;
  final LiveSocketFactory _factory;

  final _orders = StreamController<LiveOrderEvent>.broadcast();
  final _positions = StreamController<LivePosition>.broadcast();
  LiveSocket? _socket;
  Future<bool>? _starting;

  /// Off on the server: poll instead.
  bool off = false;

  /// How many tickets were asked for (tests).
  int tickets = 0;

  Stream<LiveOrderEvent> get orders => _orders.stream;
  Stream<LivePosition> get positions => _positions.stream;
  bool get connected => _socket != null;

  Future<ShopLiveTicket?> _ticket() async {
    tickets++;
    final r = await _repo.liveTicket();
    return r.dataOrNull;
  }

  /// Connects once (later calls share it). False: live is off or the
  /// ticket couldn't be had (poll instead).
  Future<bool> start() => _starting ??= _start().then((ok) {
    if (!ok) _starting = null;
    return ok;
  });

  Future<bool> _start() async {
    final first = await _ticket();
    if (first == null) {
      off = true;
      return false;
    }
    var fresh = true;
    final socket = _factory(
      url: first.url,
      path: first.path,
      auth: (send) {
        // The first connection uses the ticket just had; every
        // reconnection a new one.
        if (fresh) {
          fresh = false;
          send({'ticket': first.ticket});
          return;
        }
        unawaited(
          _ticket().then((t) {
            if (t == null) {
              off = true;
              return;
            }
            send({'ticket': t.ticket});
          }),
        );
      },
    );
    socket
      ..on('order', (data) {
        final m = _map(data);
        final id = m['id'];
        if (id != null && !_orders.isClosed) {
          _orders.add((id: '$id', status: m['status']?.toString()));
        }
      })
      ..on('position', (data) {
        final m = _map(data);
        final lat = _num(m['lat']), lng = _num(m['lng']);
        if (lat == null || lng == null || _positions.isClosed) return;
        _positions.add((
          at: GeoPoint(
            lat.toDouble(),
            lng.toDouble(),
            heading: _num(m['heading'])?.toDouble(),
            at: DateTime.tryParse('${m['at'] ?? ''}'),
          ),
          orders: [
            for (final o in (m['orders'] is List ? m['orders'] as List : []))
              (
                id: '${_map(o)['id']}',
                km: _num(_map(o)['km']),
                etaMin: _num(_map(o)['etaMin'])?.round(),
                eta: DateTime.tryParse('${_map(o)['eta'] ?? ''}'),
              ),
          ],
        ));
      })
      ..connect();
    _socket = socket;
    return true;
  }

  /// Disconnects (signed out, app in the background, nothing to follow).
  void stop() {
    _socket?.dispose();
    _socket = null;
    _starting = null;
  }

  void dispose() {
    stop();
    _orders.close();
    _positions.close();
  }
}

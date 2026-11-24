import 'dart:async';

import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../data/live/shop_live_client.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import 'shop_store.dart';

/// The live tracking of one order while its page is open. Read every
/// [every] only while the order is `on_the_way` and the app is on screen;
/// before that (picked up), read again when the order itself is refreshed
/// (the Shop's normal order refresh), on a push and on coming back; stopped
/// once delivered or cancelled. A failed read keeps what the page shows.
class ShopTrackingController extends AsyncNotifier<ShopTracking?> {
  ShopTrackingController(this.orderId);

  final String orderId;

  static const every = Duration(seconds: 10);

  Timer? _timer;
  AppLifecycleListener? _life;
  final _subs = <StreamSubscription<Object?>>[];

  /// The live updates are on (Socket.IO): no 10 s poll, only a slow
  /// check in case an update is missed.
  bool _live = false;
  bool get live => _live;

  /// Whether the poll is running (tests).
  bool get polling => _timer?.isActive ?? false;

  @override
  Future<ShopTracking?> build() async {
    ref.onDispose(() {
      _timer?.cancel();
      _life?.dispose();
      _life = null;
      for (final s in _subs) {
        unawaited(s.cancel());
      }
      _subs.clear();
      _live = false;
    });
    final client = ref.watch(shopLiveClientProvider);
    _life ??= AppLifecycleListener(
      onStateChange: (s) {
        if (s == AppLifecycleState.resumed) {
          unawaited(refresh());
          unawaited(_startLive(client));
          _schedule();
        } else {
          // Not on screen: no socket, no poll.
          _timer?.cancel();
          client.stop();
          _live = false;
        }
      },
    );
    // A push about this order: read it now.
    ref.listen(shopOrderEventsProvider, (_, next) {
      if (next.value?.order.id == orderId) unawaited(refresh());
    });
    // Not on its way yet: follow the order's own refresh instead of a poll.
    ref.listen(shopStoreProvider, (_, next) {
      final t = state.value;
      if (next.hasValue && (t == null || !(t.onTheWay || t.isDone))) {
        unawaited(refresh());
      }
    });
    final first = await _read();
    unawaited(_startLive(client));
    _schedule(first);
    return first;
  }

  /// Signed in and on screen: the live updates. `LIVE_OFF`: the poll.
  Future<void> _startLive(ShopLiveClient client) async {
    if (ref.read(authSessionProvider).value != true) return;
    final ok = await client.start();
    if (!ref.mounted || !ok) return;
    if (_subs.isEmpty) {
      _subs
        ..add(
          client.orders.listen((e) {
            if (e.id == orderId) unawaited(refresh());
          }),
        )
        ..add(client.positions.listen(_moved));
    }
    _live = true;
    _schedule();
  }

  /// The driver moved: their place, and this order's arrival.
  void _moved(LivePosition p) {
    final t = state.value;
    final mine = p.orders.where((o) => o.id == orderId).firstOrNull;
    if (t == null || mine == null) return;
    final d = t.driver;
    state = AsyncData(
      ShopTracking(
        stage: t.stage,
        stageLabel: t.stageLabel,
        etaFrom: mine.eta ?? t.etaFrom,
        etaTo: t.etaTo,
        etaOriginalFrom: t.etaOriginalFrom,
        etaOriginalTo: t.etaOriginalTo,
        driver: d == null
            ? null
            : TrackDriver(
                name: d.name,
                phone: d.phone,
                photo: d.photo,
                vehicle: d.vehicle,
                plate: d.plate,
                location: p.at,
              ),
        store: t.store,
        storeLocation: t.storeLocation,
        destination: t.destination,
        destinationLabel: t.destinationLabel,
        destinationAddress: t.destinationAddress,
        polyline: t.polyline,
        km: mine.km ?? t.km,
      ),
    );
  }

  Future<ShopTracking?> _read() async {
    final r = await ref.read(shopRepositoryProvider).tracking(orderId);
    return r.when(success: (t) => t, error: (e) => throw e);
  }

  void _schedule([ShopTracking? now]) {
    _timer?.cancel();
    final t = now ?? state.value;
    if (t == null || !t.onTheWay) return;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return;
    // Live updates on: a slow check only, in case one is missed.
    _timer = Timer.periodic(
      _live ? const Duration(seconds: 60) : every,
      (_) => unawaited(refresh()),
    );
  }

  Future<void> refresh() async {
    try {
      final next = await _read();
      if (!ref.mounted) return;
      final was = state.value?.stage;
      state = AsyncData(next);
      if (next == null || !next.onTheWay) {
        _timer?.cancel();
      } else if (!polling) {
        _schedule(next);
      }
      // A new stage: the order (its status, photos) is read again too.
      if (next != null && next.stage != was) {
        unawaited(ref.read(shopStoreProvider.notifier).refresh());
      }
    } catch (_) {
      // Keep what the page shows; the next tick tries again.
    }
  }
}

final shopTrackingProvider = AsyncNotifierProvider.autoDispose
    .family<ShopTrackingController, ShopTracking?, String>(
      ShopTrackingController.new,
    );

/// The live updates' connection, while an order page needs it.
final shopLiveClientProvider = Provider.autoDispose<ShopLiveClient>((ref) {
  final client = ShopLiveClient(ref.watch(shopRepositoryProvider));
  ref.onDispose(client.dispose);
  return client;
});

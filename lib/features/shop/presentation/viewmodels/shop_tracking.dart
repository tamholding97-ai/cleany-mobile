import 'dart:async';

import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// Whether the poll is running (tests).
  bool get polling => _timer?.isActive ?? false;

  @override
  Future<ShopTracking?> build() async {
    ref.onDispose(() {
      _timer?.cancel();
      _life?.dispose();
      _life = null;
    });
    _life ??= AppLifecycleListener(
      onStateChange: (s) {
        if (s == AppLifecycleState.resumed) {
          unawaited(refresh());
          _schedule();
        } else {
          _timer?.cancel();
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
    _schedule(first);
    return first;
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
    _timer = Timer.periodic(every, (_) => unawaited(refresh()));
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

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/utils/reloadable.dart';
import '../../core/widgets/icons.dart';
import '../../core/widgets/toast.dart';
import 'app_providers.dart';
import 'loaded_providers.dart';

/// No automatic retry of a failed provider. Riverpod's default retries
/// up to 10 times over ~45 s and shows "loading" all the while: offline,
/// Help sat on its skeleton for 22–35 s and Bookings on its shimmer
/// (QA). A failure shows the error with Retry at once; [retryFailed]
/// loads it again when the connection is back or on Retry / pull.
Duration? noAutoRetry(int retryCount, Object error) => null;

/// Loads again everything that failed: every loaded provider whose state
/// is an error (the catalogue, the bookings' repository, the config, a
/// page's list…), and every loaded [Reloadable] (the saved addresses) that
/// couldn't read, so a screen stuck after an offline start recovers
/// (QA: Bookings stayed on its shimmer until a restart).
void retryFailed(ProviderContainer container) {
  for (final p in LoadedProviders.instance.inContainer(container)) {
    try {
      // Its last reported value, never a read: a reset provider would
      // build again here, the previous member's included.
      final v = LoadedProviders.instance.lastValue(container, p);
      if (v is AsyncValue && !v.isLoading && _failed(v)) {
        container.invalidate(p);
      } else if (v is Reloadable && v.loadError != null) {
        unawaited(v.reload().catchError((Object _) {}));
      }
    } catch (_) {
      // Gone meanwhile, or not readable here: nothing to retry.
    }
  }
}

/// An error, or a [Degradable] stand-in (the app's config read offline).
bool _failed(AsyncValue<Object?> v) =>
    v.hasError ||
    switch (v.value) {
      final Degradable d => d.degraded,
      _ => false,
    };

/// Whether anything loaded in [container] is still failed (what
/// [retryFailed] would load again).
bool anyFailed(ProviderContainer container) {
  for (final p in LoadedProviders.instance.inContainer(container)) {
    try {
      final v = LoadedProviders.instance.lastValue(container, p);
      if (v is AsyncValue && !v.isLoading && _failed(v)) return true;
      if (v is Reloadable && v.loadError != null) return true;
    } catch (_) {
      // Gone meanwhile.
    }
  }
  return false;
}

/// After a reconnect or a resume, how long after the first retry to try
/// again: the device reports "online" a moment before requests go through,
/// so one retry at that instant failed again and nothing tried later (D1:
/// Shop and the saved address stayed hidden until a pull).
const recoveryBackoff = [
  Duration(seconds: 2),
  Duration(seconds: 6),
  Duration(seconds: 15),
];

/// A pull to refresh: offline, says so at once ("No internet
/// connection") and changes nothing; otherwise what failed loads again
/// too. True when there's a connection.
Future<bool> pullOnline(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final text = context.l10n.noInternet;
  var online = true;
  try {
    online = await container.read(connectivityServiceProvider).hasConnection();
  } catch (_) {
    // Unknown: try.
  }
  if (!online) {
    AppToast.show(text, icon: AppIcon.info);
    return false;
  }
  retryFailed(container);
  return true;
}

/// When the connection comes back, whatever failed meanwhile loads again
/// on its own (QA: still stuck after reconnecting).
class ConnectivityRecovery extends ConsumerStatefulWidget {
  const ConnectivityRecovery({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivityRecovery> createState() =>
      _ConnectivityRecoveryState();
}

class _ConnectivityRecoveryState extends ConsumerState<ConnectivityRecovery> {
  StreamSubscription<bool>? _sub;
  AppLifecycleListener? _life;
  Timer? _timer;
  bool? _online;

  @override
  void initState() {
    super.initState();
    try {
      _sub = ref
          .read(connectivityServiceProvider)
          .onStatusChanged
          .listen(_changed, onError: (_) {});
    } catch (_) {
      // No plugin (tests, web): nothing to follow.
    }
    _life = AppLifecycleListener(onResume: _resumed);
  }

  ProviderContainer get _container =>
      ProviderScope.containerOf(context, listen: false);

  void _changed(bool online) {
    final was = _online;
    _online = online;
    if (!online) {
      _timer?.cancel();
    } else if (was != true && mounted) {
      _recover();
    }
  }

  /// Back in the app: what failed meanwhile (or before it went to the
  /// background) loads again, when there's a connection.
  Future<void> _resumed() async {
    var online = true;
    try {
      online = await ref.read(connectivityServiceProvider).hasConnection();
    } catch (_) {
      // Unknown: try.
    }
    if (!mounted || !online) return;
    _online = true;
    _recover();
  }

  /// Retries what failed now, then after each of [recoveryBackoff] while
  /// something is still failed and the device is online.
  void _recover([int step = 0]) {
    _timer?.cancel();
    if (!mounted || _online == false) return;
    final container = _container;
    if (step > 0 && !anyFailed(container)) return;
    retryFailed(container);
    if (step < recoveryBackoff.length) {
      _timer = Timer(recoveryBackoff[step], () => _recover(step + 1));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life?.dispose();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../core/extensions/context_extensions.dart';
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
/// page's list…), so a screen stuck after an offline start recovers
/// (QA: Bookings stayed on its shimmer until a restart).
void retryFailed(ProviderContainer container) {
  for (final p in LoadedProviders.instance.inContainer(container)) {
    try {
      final v = container.read(p as ProviderListenable<Object?>);
      if (v is AsyncValue && v.hasError && !v.isLoading) {
        container.invalidate(p);
      }
    } catch (_) {
      // Gone meanwhile, or not readable here: nothing to retry.
    }
  }
}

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
  }

  void _changed(bool online) {
    final was = _online;
    _online = online;
    if (online && was != true && mounted) {
      retryFailed(ProviderScope.containerOf(context, listen: false));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

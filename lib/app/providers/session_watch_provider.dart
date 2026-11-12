import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';
import 'auth_session_provider.dart';

/// Signed out elsewhere — another browser tab, or the tokens cleared —
/// while this one still shows the app: each time the app comes back into
/// view the stored session is checked again, and without one the member
/// is signed out here too (the route guard then shows Welcome), instead
/// of waiting for the next request to fail.
final sessionWatchProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () async {
      if (!(ref.read(authSessionProvider).value ?? false)) return;
      final stillThere = await ref
          .read(storageManagerProvider)
          .hasActiveSession();
      if (!stillThere) {
        ref.read(authSessionProvider.notifier).handleSessionExpired();
      }
    },
  );
  ref.onDispose(listener.dispose);
});

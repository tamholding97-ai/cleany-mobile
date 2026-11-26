import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_storage_keys.dart';

import '../../features/catalog/presentation/providers/catalog_providers.dart';
import 'app_providers.dart';

/// The loading screen: [splash] → [reveal] (it opens, the first screen
/// settles in) → [done].
enum BootPhase { splash, reveal, done }

class BootController extends Notifier<BootPhase> {
  @override
  BootPhase build() => BootPhase.splash;

  void set(BootPhase phase) => state = phase;
}

final bootProvider = NotifierProvider<BootController, BootPhase>(
  BootController.new,
);

/// The server's last `shop.enabled` on this device (null: never read).
final _shopEnabledSavedProvider = FutureProvider<bool?>((ref) async {
  try {
    return await ref
        .read(hiveServiceProvider)
        .read<bool>(SettingsKeys.box, SettingsKeys.shopEnabled);
  } catch (_) {
    return null; // No storage (tests): the server's answer alone.
  }
});

/// The Shop tab follows the dashboard's `shop.enabled` (`GET /app/config`
/// against the API). Until the config answers, the last answer kept on
/// this device, so the tab is there from the first frame (it doesn't pop
/// in later); hidden when neither is known (nothing guessed).
final shopEnabledProvider = Provider<bool>((ref) {
  final live = ref.watch(dashboardConfigProvider).value?.shop.enabled;
  if (live != null) {
    final saved = ref.read(_shopEnabledSavedProvider).value;
    if (saved != live) {
      try {
        unawaited(
          ref
              .read(hiveServiceProvider)
              .write(SettingsKeys.box, SettingsKeys.shopEnabled, live)
              .catchError((Object _) {}),
        );
      } catch (_) {
        // No storage (tests): nothing kept.
      }
    }
    return live;
  }
  return ref.watch(_shopEnabledSavedProvider).value ?? false;
});

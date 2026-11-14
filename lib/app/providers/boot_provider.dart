import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/presentation/providers/catalog_providers.dart';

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

/// The Shop tab follows the dashboard's `shop.enabled` (`GET /app/config`
/// against the API): hidden until the server says so, and when the
/// config can't be read (nothing guessed).
final shopEnabledProvider = Provider<bool>(
  (ref) => ref.watch(dashboardConfigProvider).value?.shop.enabled ?? false,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/presentation/providers/catalog_providers.dart';
import 'api_mode_provider.dart';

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

/// The Shop tab follows the dashboard's `shop.enabled`; on until it's known.
/// Off against the API: it has no Shop yet, so no sample products show.
final shopEnabledProvider = Provider<bool>(
  (ref) =>
      !ref.watch(useApiProvider) &&
      (ref.watch(dashboardConfigProvider).value?.shop.enabled ?? true),
);

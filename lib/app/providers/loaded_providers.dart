import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;

/// Every provider loaded right now, per container — so a session ending
/// (or starting) can reset all of the member's data, not only a list kept
/// by hand: a screen added later is covered without anyone remembering
/// it. Registered on the app's container (`bootstrap.dart`).
final class LoadedProviders extends ProviderObserver {
  LoadedProviders._();

  static final instance = LoadedProviders._();

  final _loaded = Expando<Set<ProviderBase<Object?>>>();

  Set<ProviderBase<Object?>> _of(ProviderContainer container) =>
      _loaded[container] ??= {};

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) =>
      _of(context.container).add(context.provider);

  /// Only once it's gone from memory: "disposed" is also what a provider
  /// is when it's reset to load again (it then never reports being added
  /// again) — dropping it then would lose it, stale error and all.
  @override
  void didUnmountProvider(ProviderObserverContext context) =>
      _of(context.container).remove(context.provider);

  /// What [container] has loaded (a copy: resetting changes the set).
  List<ProviderBase<Object?>> inContainer(ProviderContainer container) => [
    ..._of(container),
  ];
}

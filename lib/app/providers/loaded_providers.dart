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

  /// Each provider's last value as it was reported, so the app's recovery
  /// can tell what failed **without reading it**: reading a provider that
  /// was reset rebuilds it, and after a sign-out and another sign-in that
  /// fired the previous member's requests (partner app: their 401 ended the
  /// new session).
  final _values = Expando<Map<ProviderBase<Object?>, Object?>>();

  Set<ProviderBase<Object?>> _of(ProviderContainer container) =>
      _loaded[container] ??= {};

  Map<ProviderBase<Object?>, Object?> _valuesOf(ProviderContainer c) =>
      _values[c] ??= {};

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    _of(context.container).add(context.provider);
    _valuesOf(context.container)[context.provider] = value;
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) => _valuesOf(context.container)[context.provider] = newValue;

  @override
  void didDisposeProvider(ProviderObserverContext context) =>
      _valuesOf(context.container).remove(context.provider);

  /// [provider]'s last reported value; null when it has none now (reset,
  /// disposed, or never reported).
  Object? lastValue(
    ProviderContainer container,
    ProviderBase<Object?> provider,
  ) => _valuesOf(container)[provider];

  /// Forgets [provider]'s value: it was reset and holds nothing until it
  /// builds again (and reports).
  void forget(ProviderContainer container, ProviderBase<Object?> provider) =>
      _valuesOf(container).remove(provider);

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

/// Data a provider holds outside an `AsyncValue` (the saved addresses,
/// read synchronously): what failed to load, and how to load it again, so
/// the app's recovery after a reconnect or a resume covers it too.
abstract interface class Reloadable {
  /// Why it couldn't be read (offline), while nothing is known; null once
  /// it has been.
  Object? get loadError;

  /// Reads it again; a failure keeps [loadError].
  Future<void> reload();
}

/// A provider's value that stands in for data that couldn't be read (a
/// safe default offline): the app's recovery loads the provider again, as
/// it does a failed one, until it isn't [degraded].
abstract interface class Degradable {
  bool get degraded;
}

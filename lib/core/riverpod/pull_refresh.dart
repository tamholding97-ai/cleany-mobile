import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Refreshable;

import '../../app/providers/offline_recovery.dart';

/// Pull to refresh (`AppScroll(onRefresh:)`): reads [futures] again — each
/// a provider's `.future` — and waits for all of them, so the spinner stays
/// until the screen's data is back. [also] runs alongside (a repository's
/// own reload). A failure doesn't stop the others; the screen shows its own
/// error state. Works from any widget: the container comes from [context].
Future<void> pullRefresh(
  BuildContext context,
  List<Refreshable<Future<Object?>>> futures, {
  List<Future<void> Function()> also = const [],
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  // Offline: "No internet connection" at once, the screen as it was.
  if (!await pullOnline(context)) return;
  Future<void> quiet(Future<Object?> f) =>
      f.then<void>((_) {}, onError: (_) {});
  await Future.wait([
    for (final run in also) quiet(run()),
    for (final f in futures) quiet(container.refresh(f)),
  ]);
}

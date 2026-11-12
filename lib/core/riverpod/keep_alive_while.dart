import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps an auto-disposed provider alive until [action] finishes, so a
/// reply that arrives after its sheet or screen was closed can still be
/// applied instead of touching a disposed provider.
Future<void> keepAliveWhile(Ref ref, Future<void> Function() action) async {
  final link = ref.keepAlive();
  try {
    await action();
  } finally {
    link.close();
  }
}

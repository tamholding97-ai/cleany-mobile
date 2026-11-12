import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A members-only link opened while signed out (a shared `/orders/123`
/// on the web, a notification): kept while the member signs in, then
/// opened instead of Home. Taken once.
class PendingLinkController extends Notifier<String?> {
  @override
  String? build() => null;

  /// Only a path inside the app (`/orders/123`) — never another site
  /// (`//evil.example`, `https://…`), so a crafted link can't send a
  /// member elsewhere after they sign in.
  void keep(String location) {
    if (isInternal(location)) state = location;
  }

  static bool isInternal(String location) =>
      location.startsWith('/') &&
      !location.startsWith('//') &&
      !location.contains('\\') &&
      Uri.tryParse(location)?.hasScheme == false;

  /// The link, cleared.
  String? take() {
    final link = state;
    state = null;
    return link;
  }
}

final pendingLinkProvider = NotifierProvider<PendingLinkController, String?>(
  PendingLinkController.new,
);

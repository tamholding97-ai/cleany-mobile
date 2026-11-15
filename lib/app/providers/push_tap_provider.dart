import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/updates/data/datasources/inbox_remote_data_source.dart';
import '../../features/updates/presentation/notification_target.dart';
import '../../features/updates/presentation/providers/inbox_providers.dart';
import '../router/app_page.dart';
import '../router/app_router.dart';
import '../router/app_routes.dart';
import '../router/pending_link.dart';
import 'auth_session_provider.dart';

/// A tapped push (in the background, from a cold start, or the in-app
/// banner) opens the same page as its notice in the bell
/// ([notificationTarget]), the bell itself when it names none, and marks
/// the notice read.
///
/// Until the router has a signed-in page (the session still being read
/// at a cold start, or signed out), the page is kept as the router's
/// pending link: opened over Home as soon as the member is in.
class PushTapController {
  PushTapController(this._ref) {
    _ref.listen(authSessionProvider, (_, next) {
      if (next.value == true) _markRead();
    });
  }

  final Ref _ref;
  String? _unread;

  void open(Map<String, dynamic> data) {
    final n = notificationFromPush(data);
    if (n.id.isNotEmpty) _unread = n.id;
    final to =
        notificationTarget(n) ??
        const NotificationTarget.push(AppRoutes.notifications);
    final auth = _ref.read(authSessionProvider);
    final router = _ref.read(appRouterProvider);
    final ready =
        !auth.isLoading &&
        auth.value == true &&
        topPathOf(router) != AppRoutes.start;
    if (!ready) {
      _ref.read(pendingLinkProvider.notifier).keep(to.location);
      return;
    }
    _markRead();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      to.tab ? router.go(to.location) : router.push(to.location);
    });
  }

  void _markRead() {
    final id = _unread;
    if (id == null) return;
    _unread = null;
    _ref.read(inboxStoreProvider.notifier).read(id);
  }
}

final pushTapProvider = Provider<PushTapController>(PushTapController.new);

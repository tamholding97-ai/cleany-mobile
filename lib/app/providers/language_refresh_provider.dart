import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../features/catalog/presentation/providers/catalog_providers.dart';
import '../../features/profile/presentation/providers/account_providers.dart';
import '../../features/updates/presentation/providers/inbox_providers.dart';
import 'auth_session_provider.dart';
import 'locale_provider.dart';

/// Loaded from the API in the request's language: add each screen's
/// providers here as they're built.
final List<ProviderOrFamily> _languageDependent = [
  currentUserProvider,
  // The catalogue's names come in the request's language.
  catalogProvider,
  // The API's notification titles and switches, worded by the server.
  inboxStoreProvider,
  accountStoreProvider,
];

/// The API answers in the language of each request's `Accept-Language`
/// (see `AppHeadersInterceptor`), so what's already loaded stays in the
/// old one after a switch. When a signed-in member's language changes,
/// everything loaded from the API is fetched again in the new language,
/// in place: each screen keeps its content until the new one arrives.
final languageRefreshProvider = Provider<void>((ref) {
  ref.listen(localeProvider, (previous, next) {
    // Resolved the same way as the header: the device's language when
    // there's no in-app choice.
    final device = PlatformDispatcher.instance.locale.languageCode;
    if ((previous?.languageCode ?? device) == (next?.languageCode ?? device)) {
      return;
    }
    if (!(ref.read(authSessionProvider).value ?? false)) return;
    _languageDependent.forEach(ref.invalidate);
  });
});

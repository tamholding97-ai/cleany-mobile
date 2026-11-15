import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../features/catalog/presentation/providers/catalog_providers.dart';
import '../../features/profile/presentation/providers/account_providers.dart';
import '../../features/shop/presentation/providers/shop_providers.dart';
import '../../features/shop/presentation/viewmodels/shop_store.dart';
import '../../features/support/presentation/providers/support_providers.dart';
import '../../features/updates/presentation/providers/inbox_providers.dart';
import 'auth_session_provider.dart';
import 'locale_provider.dart';

/// Loaded from the API in the request's language, for guests too: add
/// each screen's providers here as they're built.
final List<ProviderOrFamily> _publicLanguageDependent = [
  // The catalogue's names come in the request's language.
  catalogProvider,
  // `/app/config` `values`: the cancellation and decline reasons, the
  // payment methods' names (QA A6: stayed English).
  dashboardConfigProvider,
  // The Shop's names and the companies' reviews.
  shopStoreProvider,
  shopCatalogProvider,
  companyReviewsProvider,
];

/// The member's own data, worded by the server: only with a session.
final List<ProviderOrFamily> _memberLanguageDependent = [
  currentUserProvider,
  // The API's notification titles and switches.
  inboxStoreProvider,
  accountStoreProvider,
  // The support requests' types and replies.
  supportStoreProvider,
];

/// The API answers in the language of each request's `Accept-Language`
/// (see `AppHeadersInterceptor`), so what's already loaded stays in the
/// old one after a switch. When the language changes, everything loaded
/// from the API is fetched again in the new language, in place: each
/// screen keeps its content until the new one arrives. A guest's
/// catalogue and Shop too (they used to stay in the old language).
final languageRefreshProvider = Provider<void>((ref) {
  ref.listen(localeProvider, (previous, next) {
    // Resolved the same way as the header: the device's language when
    // there's no in-app choice.
    final device = PlatformDispatcher.instance.locale.languageCode;
    if ((previous?.languageCode ?? device) == (next?.languageCode ?? device)) {
      return;
    }
    _publicLanguageDependent.forEach(ref.invalidate);
    if (ref.read(authSessionProvider).value ?? false) {
      _memberLanguageDependent.forEach(ref.invalidate);
    }
  });
});

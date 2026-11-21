import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;

import '../../features/auth/presentation/device_registration.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../features/auth/presentation/viewmodels/sign_up_viewmodel.dart';
import '../../features/booking/presentation/providers/booking_providers.dart';
import '../../features/catalog/presentation/providers/catalog_providers.dart';
import '../../features/profile/presentation/providers/account_providers.dart';
import '../../features/shop/presentation/providers/shop_providers.dart';
import '../../features/support/presentation/providers/support_providers.dart';
import '../../features/updates/presentation/providers/inbox_providers.dart';
import '../router/app_router.dart';
import '../router/pending_link.dart';
import 'app_info_provider.dart';
import 'app_version_provider.dart';
import 'app_providers.dart';
import 'auth_session_provider.dart';
import 'boot_provider.dart';
import 'guest_session_provider.dart';
import 'language_refresh_provider.dart';
import 'loaded_providers.dart';
import 'locale_provider.dart';
import 'session_watch_provider.dart';
import 'theme_provider.dart';

/// The app itself, not a member's: kept across sessions. Everything else
/// loaded ([LoadedProviders]) is the member's data, and is reset.
final Set<ProviderBase<Object?>> _appProviders = {
  appConfigProvider,
  appInfoProvider,
  appVersionProvider,
  appLoggerProvider,
  analyticsServiceProvider,
  errorReporterProvider,
  connectivityServiceProvider,
  dioClientProvider,
  secureStorageServiceProvider,
  storageManagerProvider,
  hiveServiceProvider,
  networkImageCacheManagerProvider,
  screenLoaderServiceProvider,
  toastServiceProvider,
  pushNotificationServiceProvider,
  locationPermissionServiceProvider,
  appRouterProvider,
  goRouterRefreshNotifierProvider,
  pendingLinkProvider,
  localeProvider,
  themeModeProvider,
  languageRefreshProvider,
  sessionWatchProvider,
  sessionResetProvider,
  authSessionProvider,
  // The splash has run: resetting it would cover the app and take its taps.
  bootProvider,
  // Ends itself when a sign-in happens: a reset now would read it back.
  guestSessionProvider,
  // Signing in or out right now (its own logout() is still running).
  authViewModelProvider,
  // The sample's "server": who has an account and their passwords, and
  // what's been booked and ordered. Each already answers per member; a
  // real API's repositories keep nothing of their own, so this costs
  // nothing once it exists.
  authRepositoryProvider,
  accountRepositoryProvider,
  addressRepositoryProvider,
  bookingRepositoryProvider,
  catalogRepositoryProvider,
  inboxRepositoryProvider,
  sampleAccountSeedProvider,
  shopRepositoryProvider,
  shopVisitLookupProvider,
  supportRepositoryProvider,
  // Functions the booking samples keep: they read whoever is signed in now.
  bookingClockProvider,
  bookingCustomerIdProvider,
  deviceRegistrationProvider,
};

/// Set up by the sign-in that just happened — kept when it starts: the
/// profile it brought and the sign-up screens' own state.
final Set<ProviderBase<Object?>> _signInProviders = {
  currentUserProvider,
  signUpViewModelProvider,
};

/// When the session ends — logout, or the server rejecting the token —
/// nothing of the previous member may survive for the next one on this
/// device. The token and the member's API cache are already wiped by
/// `StorageManager.clearSession`; this resets everything held **in
/// memory**: every provider loaded ([LoadedProviders]) except the app's
/// own ([_appProviders]).
///
/// And when a session starts, whatever is left over is reset again: at the
/// moment a session ends its screens are still up for a frame, and
/// anything they reload then fails — that error must not greet the member
/// after signing back in.
final sessionResetProvider = Provider<void>((ref) {
  void resetLoaded({Set<ProviderBase<Object?>> keep = const {}}) {
    for (final provider in LoadedProviders.instance.inContainer(
      ref.container,
    )) {
      if (!_appProviders.contains(provider) && !keep.contains(provider)) {
        ref.invalidate(provider);
        // Nothing of it is left to retry: it builds again only for a
        // screen that reads it, with the new member.
        LoadedProviders.instance.forget(ref.container, provider);
      }
    }
  }

  ref.listen(authSessionProvider, (previous, next) {
    final wasSignedIn = previous?.value ?? false;
    final isSignedIn = next.value ?? false;
    if (wasSignedIn == isSignedIn) return;
    if (isSignedIn) {
      resetLoaded(keep: _signInProviders);
      return;
    }
    _forgetPushToken(ref);
    // The next member starts on Home, never on a page the last one had open.
    ref.read(pendingLinkProvider.notifier).take();
    resetLoaded();
  });
});

/// No more of their notifications on this device. Best effort: it may not
/// stop the sign-out.
void _forgetPushToken(Ref ref) {
  if (kIsWeb) return;
  unawaited(
    ref
        .read(pushNotificationServiceProvider)
        .deleteToken()
        .catchError((Object _) {}),
  );
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/service/auth_service.dart';
import '../../../../core/service/local_data_manager.dart';

enum SplashNavigate {
  home,
  login,
}

// final newUpdateProvider = FutureProvider.autoDispose<bool>((ref) async {
//   final shorebirdCodePush = ShorebirdCodePush();
//   final isUpdateAvailable =
//       await shorebirdCodePush.isNewPatchAvailableForDownload();
//   if (isUpdateAvailable) {
//     ref.read(isUpdateAvailableProvider.notifier).state = true;
//     await shorebirdCodePush.downloadUpdateIfAvailable();
//   }
//   return isUpdateAvailable;
// });

final isUpdateAvailableProvider = StateProvider.autoDispose<bool>((ref) {
  return false;
});

final splashProvider = FutureProvider.autoDispose<SplashNavigate>((ref) async {
  final user = await ref.read(fetchUserProvider.future);
  if (user == null) await Future.delayed(const Duration(seconds: 2));

  final hasToken =
      dataManager.getToken()?.toString().trim().isNotEmpty == true;
  if (!hasToken) {
    await dataManager.setGuestMode(true);
  }

  return SplashNavigate.home;
});

final hasInternetProvider2 = StateProvider<bool>((ref) => true);

final isInternetOk = Provider<bool>((ref) {
  final connector1 = ref.watch(hasInternetProvider);
  final connector2 = ref.watch(hasInternetProvider2);
  if (connector1.isLoading) {
    return true;
  } else if (connector1.hasValue) {
    if (connector1.value!) {
      return connector2;
    } else {
      return false;
    }
  } else {
    return connector2;
  }
});
final connectivity = Connectivity();

final hasInternetProvider = StreamProvider<bool>((ref) async* {
  ref.listenSelf((previous, next) {
    if (previous?.value == false && next.value == true) {
      ref.invalidate(hasInternetProvider2);
    }
  });
  final connectivityResult = await connectivity.checkConnectivity();
  yield connectivityResult.isOnline;
  yield* connectivity.onConnectivityChanged.map((event) {
    return event.isOnline;
  });
});

extension on List<ConnectivityResult> {
  bool get isOffline {
    return contains(ConnectivityResult.none);
  }

  bool get isOnline {
    return !isOffline;
  }
}

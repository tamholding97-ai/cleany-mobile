import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:Cleany/models/user_model.dart';
import '../../features/auth/domain/repositories/auth_repo.dart';
import '../../features/auth/domain/use_cases/login_user_use_case.dart';
import '../../features/auth/domain/use_cases/register_user_use_case.dart';
import '../../main.dart';
import '../../models/user_model.dart';
import 'local_data_manager.dart';

final userProvider = StateProvider<UserModel?>((ref) => null);

final initializeUserProvider = FutureProvider<void>((ref) async {
  final localUser = dataManager.getUser();

  if (localUser != null) {
    await Future.delayed(Duration.zero);
    ref.read(userProvider.notifier).state = localUser;
  }
});

final _userProviderListener = Provider<void>((ref) {
  ref.listen<UserModel?>(userProvider, (previous, next) {
    if (next != null) {
      dataManager.setUser(next);
    } else if (previous != null && next == null) {
      // User logged out
      dataManager.deleteUser();
    }
  });
});

final isNeedToCompleteProfile = Provider.autoDispose<bool>((ref) {
  final profile = ref.watch(userProvider);
  return [
    profile?.name,
    profile?.email,
    profile?.profilePhoto,
  ].contains(null);
});
final isInReviewProvider = Provider.autoDispose<bool>((ref) {
  if (ref.watch(isNeedToCompleteProfile)) {
    return false;
  } else {
    return ref.watch(userProvider)?.email != null;
  }
});
final canSubmitOrder = Provider.autoDispose<bool>((ref) {
  return ref.watch(isInReviewProvider) == false &&
      ref.watch(isNeedToCompleteProfile) == false;
});

final userIdProvider = Provider<String?>((ref) {
  return ref.watch(userProvider)?.id.toString();
});

final fetchUserProvider = FutureProvider.autoDispose<UserModel?>((ref) async {
  final token = dataManager.getToken();
  if (token == null) {
    return null;
  }

  final currentUser = ref.read(userProvider);
  if (currentUser != null) {
    return currentUser;
  }

  final localUser = dataManager.getUser();
  if (localUser != null) {
    return localUser;
  }

  // Fetch from API. Do not modify userProvider here (Riverpod disallows it during build).
  // Splash listener sets userProvider from this result before navigating to home.
  final res = await getIt<AuthRepo>().getMyProfile();
  return await res.fold((error) async {
    if (error.message == "notfound") {
      await dataManager.removeLoggedUser();
      return null;
    } else {
      throw error;
    }
  }, (user) async {
    await dataManager.setUser(user);
    return user;
  });
});

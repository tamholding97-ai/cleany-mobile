import 'package:Cleany/core/service/auth_service.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/auth/domain/repositories/auth_repo.dart';
import 'package:Cleany/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:Cleany/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fetches `/profile` (or equivalent) and updates [userProvider] so wallet balance matches the server.
/// Also invalidates [walletTransactionsProvider] so recent activity refreshes.
Future<void> refreshWalletUserProfile(WidgetRef ref) async {
  if (dataManager.getToken() == null) return;
  final res = await getIt<AuthRepo>().getMyProfile();
  res.fold((_) {}, (user) {
    ref.read(userProvider.notifier).state = user;
  });
  ref.invalidate(walletTransactionsProvider);
}

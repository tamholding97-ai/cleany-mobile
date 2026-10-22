import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:Cleany/features/wallet/domain/use_cases/fetch_transactions_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Full ledger from `GET transaction` (refetch after top-up if needed).
final walletTransactionsProvider =
    FutureProvider.autoDispose<List<WalletTransactionModel>>((ref) async {
  if (GuestModeGuard.requiresSignIn) {
    return [];
  }
  final result = await getIt<FetchTransactionsUseCase>().call(
    const FetchTransactionsParams(),
  );
  return result.fold(
    (failure) => throw failure,
    (list) => list,
  );
});

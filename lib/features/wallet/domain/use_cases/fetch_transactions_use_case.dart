import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:Cleany/features/wallet/domain/repositories/wallet_repo.dart';
import 'package:fpdart/fpdart.dart';

class FetchTransactionsParams {
  const FetchTransactionsParams({this.queryParameters});

  final Map<String, dynamic>? queryParameters;
}

class FetchTransactionsUseCase extends UseCaseParam<
    List<WalletTransactionModel>, FetchTransactionsParams> {
  FetchTransactionsUseCase({required this.walletRepo});

  final WalletRepo walletRepo;

  @override
  Future<Either<Failure, List<WalletTransactionModel>>> call(
      FetchTransactionsParams params) {
    return walletRepo.getTransactions(
      queryParameters: params.queryParameters,
    );
  }
}

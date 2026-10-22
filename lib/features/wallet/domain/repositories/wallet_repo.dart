import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/wallet/data/models/payment_session_model.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:fpdart/fpdart.dart';

abstract class WalletRepo {
  Future<Either<Failure, PaymentSessionResult>> createPaymentLink(double amount);

  Future<Either<Failure, List<WalletTransactionModel>>> getTransactions({
    Map<String, dynamic>? queryParameters,
  });
}

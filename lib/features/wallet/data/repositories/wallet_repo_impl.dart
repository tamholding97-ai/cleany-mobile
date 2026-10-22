import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/wallet/data/datasources/wallet_data_source.dart';
import 'package:Cleany/features/wallet/data/models/payment_session_model.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:Cleany/features/wallet/domain/repositories/wallet_repo.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

class WalletRepoImpl implements WalletRepo {
  WalletRepoImpl({required this.walletDataSource});

  final WalletDataSource walletDataSource;

  @override
  Future<Either<Failure, PaymentSessionResult>> createPaymentLink(
    double amount,
  ) async {
    try {
      final res = await walletDataSource.createPaymentLink(amount);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, List<WalletTransactionModel>>> getTransactions({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final list = await walletDataSource.getTransactions(
        queryParameters: queryParameters,
      );
      return Right(list);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }
}

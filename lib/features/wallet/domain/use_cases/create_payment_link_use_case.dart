import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/wallet/data/models/payment_session_model.dart';
import 'package:Cleany/features/wallet/domain/repositories/wallet_repo.dart';
import 'package:fpdart/fpdart.dart';

class CreatePaymentLinkUseCase
    extends UseCaseParam<PaymentSessionResult, double> {
  CreatePaymentLinkUseCase({required this.walletRepo});

  final WalletRepo walletRepo;

  @override
  Future<Either<Failure, PaymentSessionResult>> call(double amount) {
    return walletRepo.createPaymentLink(amount);
  }
}

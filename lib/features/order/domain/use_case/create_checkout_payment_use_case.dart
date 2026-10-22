import 'package:Cleany/features/order/data/models/checkout_payment_result_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';

class CreateCheckoutPaymentUseCase
    extends UseCaseParam<CheckoutPaymentResult, CreateCheckoutPaymentParams> {
  CreateCheckoutPaymentUseCase({required this.orderRepo});

  final OrderRepo orderRepo;

  @override
  Future<Either<Failure, CheckoutPaymentResult>> call(
    CreateCheckoutPaymentParams params,
  ) {
    return orderRepo.checkoutPayment(params);
  }
}

import 'package:Cleany/features/order/data/models/create_booking_result_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';

class CreateBookingUseCase
    extends UseCaseParam<CreateBookingResult, CreateBookingParams> {
  CreateBookingUseCase({required this.orderRepo});

  final OrderRepo orderRepo;

  @override
  Future<Either<Failure, CreateBookingResult>> call(
    CreateBookingParams params,
  ) {
    return orderRepo.createBooking(params);
  }
}

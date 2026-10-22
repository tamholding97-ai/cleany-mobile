import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/order/data/models/tracking_position_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:fpdart/fpdart.dart';

class FetchTrackingUseCase extends UseCaseParam<TrackingPosition?, int> {
  FetchTrackingUseCase({required this.orderRepo});

  final OrderRepo orderRepo;

  @override
  Future<Either<Failure, TrackingPosition?>> call(int bookingId) async {
    return orderRepo.getTracking(bookingId);
  }
}

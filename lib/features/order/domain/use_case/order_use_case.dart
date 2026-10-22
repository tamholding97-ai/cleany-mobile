
import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:fpdart/fpdart.dart';

class FetchOrderUseCase extends UseCaseNoParam<GetOrdersModel > {
  final OrderRepo orderRepo;

  FetchOrderUseCase({required this.orderRepo});

  @override
  Future<Either<Failure, GetOrdersModel>> call() async {
    final res = await orderRepo.getOrders();
    return res;
  }
}
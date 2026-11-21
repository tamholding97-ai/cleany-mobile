import '../../../../core/network/api_result.dart';
import '../entities/shop_entities.dart';
import '../repositories/shop_repository.dart';

class SetCartQtyUseCase {
  const SetCartQtyUseCase(this._repository);

  final ShopRepository _repository;

  Future<ApiResult<ShopCart>> call(String productId, int qty) =>
      _repository.setQty(productId, qty);
}

class AddToCartUseCase {
  const AddToCartUseCase(this._repository);

  final ShopRepository _repository;

  Future<ApiResult<ShopCart>> call(
    String productId,
    int n, {
    bool replace = false,
  }) => _repository.add(productId, n, replace: replace);
}

class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repository);

  final ShopRepository _repository;

  Future<ApiResult<String>> call(PlaceOrderRequest request) =>
      _repository.place(request);
}

class CancelOrderUseCase {
  const CancelOrderUseCase(this._repository);

  final ShopRepository _repository;

  Future<ApiResult<ShopOrder>> call(String id) => _repository.cancel(id);
}

class BuyAgainUseCase {
  const BuyAgainUseCase(this._repository);

  final ShopRepository _repository;

  Future<ApiResult<BuyAgainResult>> call(String id, {bool replace = false}) =>
      _repository.buyAgain(id, replace: replace);
}

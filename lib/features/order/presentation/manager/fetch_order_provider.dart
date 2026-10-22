import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/domain/use_case/order_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchOrderProvider = FutureProvider.autoDispose<GetOrdersModel>((ref) async {
  if (GuestModeGuard.requiresSignIn) {
    return GetOrdersModel(currentOrder: null, allOrders: []);
  }
  final orders = await getIt<FetchOrderUseCase>().call();

  return orders.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});

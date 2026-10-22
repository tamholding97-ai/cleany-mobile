import 'package:Cleany/features/order/data/data_source/order_data_source.dart';
import 'package:Cleany/features/order/data/models/checkout_payment_result_model.dart';
import 'package:Cleany/features/order/data/models/create_booking_result_model.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/data/models/tracking_position_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';

class OrderRepoImp extends OrderRepo {
  final OrderDataSource orderDataSource;

  OrderRepoImp({required this.orderDataSource});

  @override
  Future<Either<Failure, GetOrdersModel>> getOrders() async {
    try {
      final res = await orderDataSource.getOrders();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, TrackingPosition?>> getTracking(int bookingId) async {
    try {
      final res = await orderDataSource.getTracking(bookingId);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, CheckoutPaymentResult>> checkoutPayment(
    CreateCheckoutPaymentParams params,
  ) async {
    try {
      final res = await orderDataSource.checkoutPayment(
        bookingId: params.bookingId,
        paymentMethod: params.paymentMethod,
      );
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, CreateBookingResult>> createBooking(
    CreateBookingParams params,
  ) async {
    try {
      final CreateBookingResult res;
      if (params.multiPayload != null) {
        res = await orderDataSource.createBookingMulti(params.multiPayload!);
      } else {
        res = await orderDataSource.createBooking(
          serviceId: params.serviceId!,
          bookingDate: params.bookingDate!,
          startTime: params.startTime!,
          hours: params.hours!,
          address: params.address!,
          notes: params.notes!,
          staffId: params.staffId,
        );
      }
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }
}

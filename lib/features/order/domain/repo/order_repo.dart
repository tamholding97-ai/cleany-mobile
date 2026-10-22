import 'package:Cleany/features/order/data/models/checkout_payment_result_model.dart';
import 'package:Cleany/features/order/data/models/create_booking_result_model.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/data/models/tracking_position_model.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';

abstract class OrderRepo {
  Future<Either<Failure, GetOrdersModel>> getOrders();

  Future<Either<Failure, TrackingPosition?>> getTracking(int bookingId);

  Future<Either<Failure, CreateBookingResult>> createBooking(
    CreateBookingParams params,
  );

  Future<Either<Failure, CheckoutPaymentResult>> checkoutPayment(
    CreateCheckoutPaymentParams params,
  );
}

class CreateCheckoutPaymentParams {
  const CreateCheckoutPaymentParams({
    required this.bookingId,
    required this.paymentMethod,
  });

  final int bookingId;
  /// API values: `payment`, `wallet`, `cash_on_hand`.
  final String paymentMethod;
}

class CreateBookingParams {
  /// Flat fields (form body) — extend booking and legacy create.
  const CreateBookingParams.legacy({
    required this.serviceId,
    required this.bookingDate,
    required this.startTime,
    required this.hours,
    required this.address,
    required this.notes,
    this.staffId,
  }) : multiPayload = null;

  /// Nested `services` JSON (saved address id, optional `delivery_speed` = driver option id; hourly rows include `count_staff`, …).
  const CreateBookingParams.multiService(this.multiPayload)
      : serviceId = null,
        bookingDate = null,
        startTime = null,
        hours = null,
        address = null,
        notes = null,
        staffId = null;

  final Map<String, dynamic>? multiPayload;

  final int? serviceId;
  final String? bookingDate;
  final int? startTime;
  final int? hours;
  final String? address;
  final String? notes;
  /// Optional; sent as `staff_id` when extending an active order.
  final int? staffId;
}
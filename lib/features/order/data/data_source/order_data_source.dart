import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/features/order/data/models/checkout_payment_result_model.dart';
import 'package:Cleany/features/order/data/models/create_booking_result_model.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/data/models/tracking_position_model.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../../../core/service/webservice/dio_helper.dart';

final Logger _orderDsLogger = Logger();

abstract class OrderDataSource {
  Future<GetOrdersModel> getOrders();

  /// GET `tracking/{bookingId}` — live driver coordinates.
  Future<TrackingPosition?> getTracking(int bookingId);

  Future<CheckoutPaymentResult> checkoutPayment({
    required int bookingId,
    required String paymentMethod,
  });

  Future<CreateBookingResult> createBooking({
    required int serviceId,
    required String bookingDate,
    required int startTime,
    required int hours,
    required String address,
    required String notes,
    int? staffId,
  });

  Future<CreateBookingResult> createBookingMulti(
    Map<String, dynamic> body,
  );
}

class OrderDataSourceImp extends OrderDataSource {
  final ApiService apiService;

  OrderDataSourceImp({required this.apiService});

  @override
  Future<CheckoutPaymentResult> checkoutPayment({
    required int bookingId,
    required String paymentMethod,
  }) async {
    _orderDsLogger.i('🔵 DataSource: Sending checkout payment');
    try {
      final res = await apiService.post<Map<String, dynamic>>(
        url: ApiPath.checkout,
        requestBody: {
          'booking_id': bookingId,
          'payment_method': paymentMethod,
        },
        returnDataOnly: false,
      );
      final map = Map<String, dynamic>.from(res);
      final ok = map['success'] == true;
      if (!ok) {
        _orderDsLogger.e('❌ DataSource: Checkout rejected — $map');
        final ro = RequestOptions(path: ApiPath.checkout);
        final code = map['status'];
        final statusCode = code is int
            ? code
            : (code is String ? int.tryParse(code) : null) ??
                422;
        throw DioException(
          requestOptions: ro,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: ro,
            statusCode: statusCode,
            data: map,
          ),
        );
      }
      _orderDsLogger.i('✅ DataSource: Checkout success');
      return CheckoutPaymentResult.fromApiResponse(map);
    } catch (e, st) {
      _orderDsLogger.e('❌ DataSource: Checkout error — $e\n$st');
      rethrow;
    }
  }

  @override
  Future<GetOrdersModel> getOrders() async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.orders,
      returnDataOnly: true,
    );
    return GetOrdersModel.fromJson(Map<String, dynamic>.from(res));
  }

  @override
  Future<TrackingPosition?> getTracking(int bookingId) async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.tracking(bookingId),
      returnDataOnly: false,
    );
    final root = Map<String, dynamic>.from(res);
    final data = root['data'];
    if (data is Map) {
      final parsed =
          TrackingPosition.tryParse(Map<String, dynamic>.from(data));
      if (parsed != null) return parsed;
    }
    return TrackingPosition.tryParse(root);
  }

  @override
  Future<CreateBookingResult> createBooking({
    required int serviceId,
    required String bookingDate,
    required int startTime,
    required int hours,
    required String address,
    required String notes,
    int? staffId,
  }) async {
    _orderDsLogger.i('🔵 DataSource: Sending booking request');
    try {
      final body = <String, dynamic>{
        'service_id': serviceId,
        'booking_date': bookingDate,
        'start_time': startTime,
        'hours': hours,
        'address': address,
        'notes': notes,
      };
      if (staffId != null) {
        body['staff_id'] = staffId;
      }
      final res = await apiService.post<Map<String, dynamic>>(
        url: ApiPath.orders,
        requestBody: body,
        additionalHeaders: {
          Headers.contentTypeHeader: Headers.formUrlEncodedContentType,
        },
        returnDataOnly: false,
      );
      final map = Map<String, dynamic>.from(res);
      final ok = map['success'] == true;
      if (!ok) {
        final msg = map['message']?.toString() ??
            map['errors']?.toString() ??
            'Booking failed';
        _orderDsLogger.e('❌ DataSource: Booking rejected — $msg');
        final ro = RequestOptions(path: ApiPath.orders);
        throw DioException(
          requestOptions: ro,
          message: msg,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: ro,
            statusCode: 400,
            data: {'message': msg},
          ),
        );
      }
      _orderDsLogger.i('✅ DataSource: Booking success');
      return CreateBookingResult.fromApiResponse(map);
    } catch (e, st) {
      _orderDsLogger.e('❌ DataSource: Error — $e\n$st');
      rethrow;
    }
  }

  @override
  Future<CreateBookingResult> createBookingMulti(
    Map<String, dynamic> body,
  ) async {
    _orderDsLogger.i('🔵 DataSource: Sending multi-service booking (JSON)');
    try {
      final res = await apiService.post<Map<String, dynamic>>(
        url: ApiPath.orders,
        requestBody: body,
        returnDataOnly: false,
      );
      final map = Map<String, dynamic>.from(res);
      final ok = map['success'] == true;
      if (!ok) {
        final msg = map['message']?.toString() ??
            map['errors']?.toString() ??
            'Booking failed';
        _orderDsLogger.e('❌ DataSource: Booking rejected — $msg');
        final ro = RequestOptions(path: ApiPath.orders);
        throw DioException(
          requestOptions: ro,
          message: msg,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: ro,
            statusCode: 400,
            data: {'message': msg},
          ),
        );
      }
      _orderDsLogger.i('✅ DataSource: Booking success');
      return CreateBookingResult.fromApiResponse(map);
    } catch (e, st) {
      _orderDsLogger.e('❌ DataSource: Error — $e\n$st');
      rethrow;
    }
  }
}

// To parse this JSON data, do
//
//     final getOrdersModel = getOrdersModelFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetOrdersModel getOrdersModelFromJson(String str) => GetOrdersModel.fromJson(json.decode(str));

/// Fills `address` on the order map from the parent envelope when the API omits it on `current_order`.
Map<String, dynamic> _mergeOrderAddressFromEnvelope(
  Map<String, dynamic> order,
  Map<String, dynamic> envelope,
) {
  final existing = order['address']?.toString().trim();
  if (existing != null && existing.isNotEmpty) return order;

  for (final key in [
    'address',
    'pickup_address',
    'delivery_address',
    'location',
    'full_address',
  ]) {
    final v = envelope[key];
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty) {
      order['address'] = s;
      break;
    }
  }
  return order;
}

/// Fills `address_ar` on the order map from the parent envelope when the API omits it on `current_order`.
Map<String, dynamic> _mergeOrderAddressArFromEnvelope(
  Map<String, dynamic> order,
  Map<String, dynamic> envelope,
) {
  final existing = order['address_ar']?.toString().trim();
  if (existing != null && existing.isNotEmpty) return order;

  for (final key in [
    'address_ar',
    'pickup_address_ar',
    'delivery_address_ar',
    'location_ar',
    'full_address_ar',
  ]) {
    final v = envelope[key];
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty) {
      order['address_ar'] = s;
      break;
    }
  }
  return order;
}

String getOrdersModelToJson(GetOrdersModel data) => json.encode(data.toJson());

class GetOrdersModel {
    final Order? currentOrder;
    final List<Order>? allOrders;

    GetOrdersModel({
        this.currentOrder,
        this.allOrders,
    });

    factory GetOrdersModel.fromJson(Map<String, dynamic> json) => GetOrdersModel(
        currentOrder: json["current_order"] == null
            ? null
            : Order.fromJson(
                _mergeOrderAddressArFromEnvelope(
                  _mergeOrderAddressFromEnvelope(
                    Map<String, dynamic>.from(json["current_order"] as Map),
                    json,
                  ),
                  json,
                ),
              ),
        allOrders: json["all_orders"] == null
            ? []
            : List<Order>.from(
                json["all_orders"]!.map(
                  (x) => Order.fromJson(
                    _mergeOrderAddressArFromEnvelope(
                      _mergeOrderAddressFromEnvelope(
                        Map<String, dynamic>.from(x as Map),
                        json,
                      ),
                      json,
                    ),
                  ),
                ),
              ),
    );

    Map<String, dynamic> toJson() => {
        "current_order": currentOrder?.toJson(),
        "all_orders": allOrders == null ? [] : List<dynamic>.from(allOrders!.map((x) => x.toJson())),
    };
}

class Order {
    final int? id;
    final int? serviceId;
    final int? companyId;
    final int? staffId;
    final String? staffName;
    final String? staffNameAr;
    final String? serviceName;
    final String? serviceNameAr;
    final String? status;
    final String? statusAr;
    final DateTime? bookingDate;
    final String? startTime;
    final String? endTime;
    final String? paymentStatus;
    final String? paymentStatusAr;
    final String? paymentMethod;
    final String? paymentMethodAr;
    final String? address;
    final String? addressAr;
    final String? notes;
    final String? notesAr;
    final int? hours;
    final String? unitPrice;
    final String? unitPriceAr;
    final int? discountApplied;
    final String? totalPrice;
    final String? totalPriceAr;
    final String? createdAt;

    Order({
        this.id,
        this.serviceId,
        this.companyId,
        this.serviceName,
        this.serviceNameAr,
        this.staffId,
        this.staffName,
        this.staffNameAr,
        this.status,
        this.statusAr,
        this.bookingDate,
        this.startTime,
        this.endTime,
        this.paymentStatus,
        this.paymentStatusAr,
        this.paymentMethod,
        this.paymentMethodAr,
        this.address,
        this.addressAr,
        this.notes,
        this.notesAr,
        this.hours,
        this.unitPrice,
        this.unitPriceAr,
        this.discountApplied,
        this.totalPrice,
        this.totalPriceAr,
        this.createdAt,
    });

    factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json["id"],
        serviceId: json["service_id"],
        companyId: json["company_id"],
        staffId: json["staff_id"],
        staffName: json["staff_name"]?.toString(),
        staffNameAr: json["staff_name_ar"]?.toString(),

        serviceName: json["service_name"]?.toString(),
        serviceNameAr: json["service_name_ar"]?.toString(),
        status: json["status"]?.toString(),
        statusAr: json["status_ar"]?.toString(),
        bookingDate: json["booking_date"] == null ? null : DateTime.parse(json["booking_date"]),
        startTime: json["start_time"]?.toString(),
        endTime: json["end_time"]?.toString(),
        paymentStatus: json["payment_status"]?.toString(),
        paymentStatusAr: json["payment_status_ar"]?.toString(),
        paymentMethod: json["payment_method"]?.toString(),
        paymentMethodAr: json["payment_method_ar"]?.toString(),
        address: _parseAddressField(json),
        addressAr: _parseAddressArField(json),
        notes: json["notes"]?.toString(),
        notesAr: json["notes_ar"]?.toString(),
        hours: json["hours"],
        unitPrice: json["unit_price"]?.toString(),
        unitPriceAr: json["unit_price_ar"]?.toString(),
        discountApplied: json["discount_applied"],
        totalPrice: json["total_price"]?.toString(),
        totalPriceAr: json["total_price_ar"]?.toString(),
        createdAt: json["created_at"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "service_id": serviceId,
        "company_id": companyId,
        "service_name": serviceName,
        "service_name_ar": serviceNameAr,
        "status": status,
        "status_ar": statusAr,
        "staff_id": staffId,
        "staff_name": staffName,
        "staff_name_ar": staffNameAr,
        "booking_date": "${bookingDate!.year.toString().padLeft(4, '0')}-${bookingDate!.month.toString().padLeft(2, '0')}-${bookingDate!.day.toString().padLeft(2, '0')}",
        "start_time": startTime,
        "end_time": endTime,
        "payment_status": paymentStatus,
        "payment_status_ar": paymentStatusAr,
        "payment_method": paymentMethod,
        "payment_method_ar": paymentMethodAr,
        "address": address,
        "address_ar": addressAr,
        "notes": notes,
        "notes_ar": notesAr,
        "hours": hours,
        "unit_price": unitPrice,
        "unit_price_ar": unitPriceAr,
        "discount_applied": discountApplied,
        "total_price": totalPrice,
        "total_price_ar": totalPriceAr,
        "created_at": createdAt,
    };

    String get localizedStaffName {
      if (LocaleHelper.isArabic()) {
        return staffNameAr ?? staffName ?? '';
      }
      return staffName ?? staffNameAr ?? '';
    }

    String get localizedServiceName {
      if (LocaleHelper.isArabic()) {
        return serviceNameAr ?? serviceName ?? '';
      }
      return serviceName ?? serviceNameAr ?? '';
    }

    String get localizedStatus {
      if (LocaleHelper.isArabic()) {
        return statusAr ?? status ?? '';
      }
      return status ?? statusAr ?? '';
    }

    String get localizedPaymentStatus {
      if (LocaleHelper.isArabic()) {
        return paymentStatusAr ?? paymentStatus ?? '';
      }
      return paymentStatus ?? paymentStatusAr ?? '';
    }

    String get localizedPaymentMethod {
      if (LocaleHelper.isArabic()) {
        return paymentMethodAr ?? paymentMethod ?? '';
      }
      return paymentMethod ?? paymentMethodAr ?? '';
    }

    String get localizedAddress {
      if (LocaleHelper.isArabic()) {
        return addressAr ?? address ?? '';
      }
      return address ?? addressAr ?? '';
    }

    String get localizedNotes {
      if (LocaleHelper.isArabic()) {
        return notesAr ?? notes ?? '';
      }
      return notes ?? notesAr ?? '';
    }

    String get localizedUnitPrice {
      if (LocaleHelper.isArabic()) {
        return unitPriceAr ?? unitPrice ?? '';
      }
      return unitPrice ?? unitPriceAr ?? '';
    }

    String get localizedTotalPrice {
      if (LocaleHelper.isArabic()) {
        return totalPriceAr ?? totalPrice ?? '';
      }
      return totalPrice ?? totalPriceAr ?? '';
    }
}

String? _parseAddressField(Map<String, dynamic> json) {
  for (final key in [
    'address',
    'pickup_address',
    'delivery_address',
    'location',
    'full_address',
  ]) {
    final raw = json[key];
    if (raw == null) continue;
    if (raw is Map) {
      final line = raw['line'] ?? raw['address'] ?? raw['full'];
      if (line != null) {
        final s = line.toString().trim();
        if (s.isNotEmpty) return s;
      }
      continue;
    }
    final s = raw.toString().trim();
    if (s.isNotEmpty) return s;
  }
  return null;
}

String? _parseAddressArField(Map<String, dynamic> json) {
  for (final key in [
    'address_ar',
    'pickup_address_ar',
    'delivery_address_ar',
    'location_ar',
    'full_address_ar',
  ]) {
    final raw = json[key];
    if (raw == null) continue;
    if (raw is Map) {
      final line = raw['line'] ?? raw['address'] ?? raw['full'];
      if (line != null) {
        final s = line.toString().trim();
        if (s.isNotEmpty) return s;
      }
      continue;
    }
    final s = raw.toString().trim();
    if (s.isNotEmpty) return s;
  }
  return null;
}

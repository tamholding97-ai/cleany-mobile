// To parse this JSON data, do
//
//     final getAvailableSlotsByComapny = getAvailableSlotsByComapnyFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

List<GetAvailableSlotsByComapny> getAvailableSlotsByComapnyFromJson(String str) => List<GetAvailableSlotsByComapny>.from(json.decode(str).map((x) => GetAvailableSlotsByComapny.fromJson(x)));

String getAvailableSlotsByComapnyToJson(List<GetAvailableSlotsByComapny> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

DateTime? _parseDateTime(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}

class GetAvailableSlotsByComapny {
    final int? id;
    final int? companyId;
    final String? image;
    final String? serviceName;
    final String? serviceNameAr;
    final String? price;
    final String? priceAr;
    final String? priceToday;
    final String? priceTodayAr;
    final int? discount;
    final String? standardBags;
    final String? standardBagsAr;
    final int? maxStaff;
    final int? priceStaff;
    /// Add-on price when customer opts in for materials (API `with_material`; "0" = none).
    final String? withMaterial;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final List<Availability>? availabilities;
    final List<ServiceLineItem>? serviceItems;
    /// Delivery / speed options for this price block (API `driver_services` on the slot row).
    final List<DriverServiceOption>? driverServices;

    GetAvailableSlotsByComapny({
        this.id,
        this.companyId,
        this.image,
        this.serviceName,
        this.serviceNameAr,
        this.price,
        this.priceAr,
        this.priceToday,
        this.priceTodayAr,
        this.discount,
        this.standardBags,
        this.standardBagsAr,
        this.maxStaff,
        this.priceStaff,
        this.withMaterial,
        this.createdAt,
        this.updatedAt,
        this.availabilities,
        this.serviceItems,
        this.driverServices,
    });

    factory GetAvailableSlotsByComapny.fromJson(Map<String, dynamic> json) => GetAvailableSlotsByComapny(
        id: json["id"],
        companyId: json["company_id"],
        image: json["image"]?.toString(),
        serviceName: json["service_name"]?.toString(),
        serviceNameAr: json["service_name_ar"]?.toString(),
        price: json["price"]?.toString(),
        priceAr: json["price_ar"]?.toString(),
        priceToday: json["price_today"]?.toString(),
        priceTodayAr: json["price_today_ar"]?.toString(),
        discount: _parseInt(json["discount"]),
        standardBags: json["standard_bags"]?.toString(),
        standardBagsAr: json["standard_bags_ar"]?.toString(),
        maxStaff: _parseInt(json["max_staff"]),
        priceStaff: _parseInt(json["price_staff"]),
        withMaterial: json["with_material"]?.toString(),
        createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"].toString()),
        updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"].toString()),
        availabilities: json["availabilities"] == null ? [] : List<Availability>.from(json["availabilities"]!.map((x) => Availability.fromJson(x))),
        serviceItems: json["service_items"] == null ? [] : List<ServiceLineItem>.from(json["service_items"]!.map((x) => ServiceLineItem.fromJson(x))),
        driverServices: json["driver_services"] == null
            ? []
            : List<DriverServiceOption>.from(
                json["driver_services"]!.map((x) => DriverServiceOption.fromJson(x)),
              ),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "company_id": companyId,
        "image": image,
        "service_name": serviceName,
        "service_name_ar": serviceNameAr,
        "price": price,
        "price_ar": priceAr,
        "price_today": priceToday,
        "price_today_ar": priceTodayAr,
        "discount": discount,
        "standard_bags": standardBags,
        "standard_bags_ar": standardBagsAr,
        "max_staff": maxStaff,
        "price_staff": priceStaff,
        "with_material": withMaterial,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "availabilities": availabilities == null ? [] : List<dynamic>.from(availabilities!.map((x) => x.toJson())),
        "service_items": serviceItems == null ? [] : List<dynamic>.from(serviceItems!.map((x) => x.toJson())),
        "driver_services": driverServices == null
            ? []
            : List<dynamic>.from(driverServices!.map((x) => x.toJson())),
    };

    String get localizedServiceName {
      if (LocaleHelper.isArabic()) {
        return serviceNameAr ?? serviceName ?? '';
      }
      return serviceName ?? serviceNameAr ?? '';
    }

    String get localizedPrice {
      if (LocaleHelper.isArabic()) {
        return priceAr ?? price ?? '';
      }
      return price ?? priceAr ?? '';
    }

    String get localizedPriceToday {
      if (LocaleHelper.isArabic()) {
        return priceTodayAr ?? priceToday ?? '';
      }
      return priceToday ?? priceTodayAr ?? '';
    }

    String get localizedStandardBags {
      if (LocaleHelper.isArabic()) {
        return standardBagsAr ?? standardBags ?? '';
      }
      return standardBags ?? standardBagsAr ?? '';
    }
}

class ServiceLineItem {
  final int? id;
  final int? serviceId;
  final String? name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final String? price;
  final String? image;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<DriverServiceOption>? driverServices;

  ServiceLineItem({
    this.id,
    this.serviceId,
    this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    this.price,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.driverServices,
  });

  factory ServiceLineItem.fromJson(Map<String, dynamic> json) => ServiceLineItem(
        id: json["id"],
        serviceId: json["service_id"],
        name: json["name"]?.toString(),
        nameAr: json["name_ar"]?.toString(),
        description: json["description"]?.toString(),
        descriptionAr: json["description_ar"]?.toString(),
        price: json["price"]?.toString(),
        image: json["image"]?.toString(),
        createdAt: _parseDateTime(json["created_at"]),
        updatedAt: _parseDateTime(json["updated_at"]),
        driverServices: json["driver_services"] == null
            ? []
            : List<DriverServiceOption>.from(
                json["driver_services"]!.map((x) => DriverServiceOption.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "service_id": serviceId,
        "name": name,
        "name_ar": nameAr,
        "description": description,
        "description_ar": descriptionAr,
        "price": price,
        "image": image,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "driver_services": driverServices == null
            ? []
            : List<dynamic>.from(driverServices!.map((x) => x.toJson())),
      };

  String get localizedName {
    if (LocaleHelper.isArabic()) {
      return nameAr ?? name ?? '';
    }
    return name ?? nameAr ?? '';
  }

  String get localizedDescription {
    if (LocaleHelper.isArabic()) {
      return descriptionAr ?? description ?? '';
    }
    return description ?? descriptionAr ?? '';
  }
}

class DriverServiceOption {
  final int? id;
  final int? serviceItemId;
  final String? title;
  final String? titleAr;
  final String? desc;
  final String? descAr;
  final String? price;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DriverServiceOption({
    this.id,
    this.serviceItemId,
    this.title,
    this.titleAr,
    this.desc,
    this.descAr,
    this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory DriverServiceOption.fromJson(Map<String, dynamic> json) => DriverServiceOption(
        id: json["id"],
        serviceItemId: json["service_item_id"],
        title: json["title"]?.toString(),
        titleAr: json["title_ar"]?.toString(),
        desc: json["desc"]?.toString(),
        descAr: json["desc_ar"]?.toString(),
        price: json["price"]?.toString(),
        createdAt: _parseDateTime(json["created_at"]),
        updatedAt: _parseDateTime(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "service_item_id": serviceItemId,
        "title": title,
        "title_ar": titleAr,
        "desc": desc,
        "desc_ar": descAr,
        "price": price,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };

  String get localizedTitle {
    if (LocaleHelper.isArabic()) {
      return titleAr ?? title ?? '';
    }
    return title ?? titleAr ?? '';
  }

  String get localizedDesc {
    if (LocaleHelper.isArabic()) {
      return descAr ?? desc ?? '';
    }
    return desc ?? descAr ?? '';
  }
}

class Availability {
    final int? id;
    final int? companyId;
    final int? serviceId;
    final String? dayOfWeek;
    final String? dayOfWeekAr;
    final String? startTime;
    final String? endTime;
    /// `1` = available, `0` = not available (API `is_available`).
    final int? isAvailable;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    Availability({
        this.id,
        this.companyId,
        this.serviceId,
        this.dayOfWeek,
        this.dayOfWeekAr,
        this.startTime,
        this.endTime,
        this.isAvailable,
        this.createdAt,
        this.updatedAt,
    });

    factory Availability.fromJson(Map<String, dynamic> json) => Availability(
        id: json["id"],
        companyId: json["company_id"],
        serviceId: json["service_id"],
        dayOfWeek: json["day_of_week"]?.toString(),
        dayOfWeekAr: json["day_of_week_ar"]?.toString(),
        startTime: json["start_time"],
        endTime: json["end_time"],
        isAvailable: json["is_available"] is int
            ? json["is_available"] as int
            : int.tryParse('${json["is_available"] ?? ''}'),
        createdAt: _parseDateTime(json["created_at"]),
        updatedAt: _parseDateTime(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "company_id": companyId,
        "service_id": serviceId,
        "day_of_week": dayOfWeek,
        "day_of_week_ar": dayOfWeekAr,
        "start_time": startTime,
        "end_time": endTime,
        "is_available": isAvailable,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

    String get localizedDayOfWeek {
      if (LocaleHelper.isArabic()) {
        return dayOfWeekAr ?? dayOfWeek ?? '';
      }
      return dayOfWeek ?? dayOfWeekAr ?? '';
    }
}

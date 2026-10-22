// To parse this JSON data, do
//
//     final getCategoryDetails = getCategoryDetailsFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetCategoryDetails getCategoryDetailsFromJson(String str) => GetCategoryDetails.fromJson(json.decode(str));

String getCategoryDetailsToJson(GetCategoryDetails data) => json.encode(data.toJson());

class GetCategoryDetails {
    final bool? success;
    final int? status;
    final String? message;
    final String? messageAr;
    final List<Datum>? data;

    GetCategoryDetails({
        this.success,
        this.status,
        this.message,
        this.messageAr,
        this.data,
    });

    factory GetCategoryDetails.fromJson(Map<String, dynamic> json) => GetCategoryDetails(
        success: json["success"],
        status: json["status"],
        message: json["message"]?.toString(),
        messageAr: json["message_ar"]?.toString(),
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "status": status,
        "message": message,
        "message_ar": messageAr,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };

    String get localizedMessage {
      if (LocaleHelper.isArabic()) {
        return messageAr ?? message ?? '';
      }
      return message ?? messageAr ?? '';
    }
}

class Datum {
    final int? id;
    final String? name;
    final String? nameAr;
    final String? logo;
    final String? description;
    final String? descriptionAr;
    final String? rating;
    final String? ratingAr;
    final String? hourlyRate;
    final String? hourlyRateAr;
    final int? isVerified;
    final dynamic regionId;
    final int? freeDelivery;
    final List<Service>? services;
    final List<Specialty>? specialties;

    Datum({
        this.id,
        this.name,
        this.nameAr,
        this.logo,
        this.description,
        this.descriptionAr,
        this.rating,
        this.ratingAr,
        this.hourlyRate,
        this.hourlyRateAr,
        this.isVerified,
        this.regionId,
        this.freeDelivery,
        this.services,
        this.specialties,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        logo: json["logo"],
        description: json["description"],
        descriptionAr: json["description_ar"]?.toString(),
        rating: json["rating"]?.toString(),
        ratingAr: json["rating_ar"]?.toString(),
        hourlyRate: json["hourly_rate"]?.toString(),
        hourlyRateAr: json["hourly_rate_ar"]?.toString(),
        isVerified: json["is_verified"],
        regionId: json["region_id"],
        freeDelivery: json["free_delivery"],
        services: json["services"] == null ? [] : List<Service>.from(json["services"]!.map((x) => Service.fromJson(x))),
        specialties: json["specialties"] == null ? [] : List<Specialty>.from(json["specialties"]!.map((x) => Specialty.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "logo": logo,
        "description": description,
        "description_ar": descriptionAr,
        "rating": rating,
        "rating_ar": ratingAr,
        "hourly_rate": hourlyRate,
        "hourly_rate_ar": hourlyRateAr,
        "is_verified": isVerified,
        "region_id": regionId,
        "free_delivery": freeDelivery,
        "services": services == null ? [] : List<dynamic>.from(services!.map((x) => x.toJson())),
        "specialties": specialties == null ? [] : List<dynamic>.from(specialties!.map((x) => x.toJson())),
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

    String get localizedRating {
      if (LocaleHelper.isArabic()) {
        return ratingAr ?? rating ?? '';
      }
      return rating ?? ratingAr ?? '';
    }

    String get localizedHourlyRate {
      if (LocaleHelper.isArabic()) {
        return hourlyRateAr ?? hourlyRate ?? '';
      }
      return hourlyRate ?? hourlyRateAr ?? '';
    }
}

class Service {
    final int? id;
    final String? name;
    final String? nameAr;
    final String? standardBags;
    final String? standardBagsAr;

    Service({
        this.id,
        this.name,
        this.nameAr,
        this.standardBags,
        this.standardBagsAr,
    });

    factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json["id"] is int ? json["id"] as int : int.tryParse('${json["id"] ?? ''}'),
        name: json["name"]?.toString(),
        nameAr: json["name_ar"]?.toString(),
        standardBags: json["standard_bags"]?.toString(),
        standardBagsAr: json["standard_bags_ar"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "standard_bags": standardBags,
        "standard_bags_ar": standardBagsAr,
    };

    String get localizedName {
      if (LocaleHelper.isArabic()) {
        return nameAr ?? name ?? '';
      }
      return name ?? nameAr ?? '';
    }
}

class Specialty {
    final int? id;
    final String? name;
    final String? nameAr;
    final int? isActive;
    final int? companyId;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    Specialty({
        this.id,
        this.name,
        this.nameAr,
        this.isActive,
        this.companyId,
        this.createdAt,
        this.updatedAt,
    });

    factory Specialty.fromJson(Map<String, dynamic> json) => Specialty(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        isActive: json["is_active"],
        companyId: json["company_id"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "is_active": isActive,
        "company_id": companyId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

    String get localizedName {
      if (LocaleHelper.isArabic()) {
        return nameAr ?? name ?? '';
      }
      return name ?? nameAr ?? '';
    }
}

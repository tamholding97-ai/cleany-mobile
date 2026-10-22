// To parse this JSON data, do
//
//     final getCompanies = getCompaniesFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetCompanies getCompaniesFromJson(String str) => GetCompanies.fromJson(json.decode(str));

String getCompaniesToJson(GetCompanies data) => json.encode(data.toJson());

class GetCompanies {
    final int? id;
    final String? name;
    final String? nameAr;
    final String? logo;
    final String? description;
    final String? descriptionAr;
    final String? rating;
    final String? ratingAr;
    final int? isVerified;
    final String? price;
    final String? priceAr;
    final int? freeDelivery;
    /// Max selectable cleaners on booking (from company details).
    final int? maxStaff;
    /// Price per cleaner (same currency as hourly rate UI).
    final int? priceStaff;
    final List<Service>? services;
    final List<Specialty>? specialties;

    GetCompanies({
        this.id,
        this.name,
        this.nameAr,
        this.logo,
        this.description,
        this.descriptionAr,
        this.rating,
        this.ratingAr,
        this.isVerified,
        this.price,
        this.priceAr,
        this.freeDelivery,
        this.maxStaff,
        this.priceStaff,
        this.services,
        this.specialties,
    });

    factory GetCompanies.fromJson(Map<String, dynamic> json) => GetCompanies(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        logo: json["logo"],
        description: json["description"],
        descriptionAr: json["description_ar"]?.toString(),
        rating: json["rating"]?.toString(),
        ratingAr: json["rating_ar"]?.toString(),
        isVerified: json["is_verified"],
        price: json["price"]?.toString(),
        priceAr: json["price_ar"]?.toString(),
        freeDelivery: json["free_delivery"],
        maxStaff: json["max_staff"] is int
            ? json["max_staff"] as int
            : int.tryParse('${json["max_staff"] ?? ''}'),
        priceStaff: json["price_staff"] is int
            ? json["price_staff"] as int
            : int.tryParse('${json["price_staff"] ?? ''}'),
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
        "is_verified": isVerified,
        "price": price,
        "price_ar": priceAr,
        "free_delivery": freeDelivery,
        "max_staff": maxStaff,
        "price_staff": priceStaff,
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

    String get localizedPrice {
      if (LocaleHelper.isArabic()) {
        return priceAr ?? price ?? '';
      }
      return price ?? priceAr ?? '';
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
        name: json["name"]?.toString(),
        nameAr: json["name_ar"]?.toString(),
        id: json["id"],
        standardBags: json["standard_bags"]?.toString(),
        standardBagsAr: json["standard_bags_ar"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "name_ar": nameAr,
        "id": id,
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

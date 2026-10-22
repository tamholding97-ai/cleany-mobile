import 'package:Cleany/helper/locale_helper.dart';

class FavouritePivot {
  final int? userId;
  final int? companyId;

  FavouritePivot({this.userId, this.companyId});

  factory FavouritePivot.fromJson(Map<String, dynamic> json) => FavouritePivot(
        userId: json['user_id'],
        companyId: json['company_id'],
      );
}

/// Company row from `GET /favourites` (same shape as companies + optional pivot).
class FavouriteCompany {
  final int? id;
  final String? name;
  final String? nameAr;
  final String? logo;
  final String? address;
  final String? addressAr;
  final String? phone;
  final String? phoneAr;
  final String? description;
  final String? descriptionAr;
  final String? rating;
  final String? ratingAr;
  final int? isVerified;
  final String? hourlyRate;
  final String? hourlyRateAr;
  final int? freeDelivery;
  final int? adminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final FavouritePivot? pivot;

  FavouriteCompany({
    this.id,
    this.name,
    this.nameAr,
    this.logo,
    this.address,
    this.addressAr,
    this.phone,
    this.phoneAr,
    this.description,
    this.descriptionAr,
    this.rating,
    this.ratingAr,
    this.isVerified,
    this.hourlyRate,
    this.hourlyRateAr,
    this.freeDelivery,
    this.adminId,
    this.createdAt,
    this.updatedAt,
    this.pivot,
  });

  factory FavouriteCompany.fromJson(Map<String, dynamic> json) =>
      FavouriteCompany(
        id: json['id'],
        name: json['name']?.toString(),
        nameAr: json['name_ar']?.toString(),
        logo: json['logo']?.toString(),
        address: json['address']?.toString(),
        addressAr: json['address_ar']?.toString(),
        phone: json['phone']?.toString(),
        phoneAr: json['phone_ar']?.toString(),
        description: json['description']?.toString(),
        descriptionAr: json['description_ar']?.toString(),
        rating: json['rating']?.toString(),
        ratingAr: json['rating_ar']?.toString(),
        isVerified: json['is_verified'],
        hourlyRate: json['hourly_rate']?.toString(),
        hourlyRateAr: json['hourly_rate_ar']?.toString(),
        freeDelivery: json['free_delivery'],
        adminId: json['admin_id'],
        createdAt: json['created_at'] == null
            ? null
            : DateTime.tryParse(json['created_at'].toString()),
        updatedAt: json['updated_at'] == null
            ? null
            : DateTime.tryParse(json['updated_at'].toString()),
        pivot: json['pivot'] is Map<String, dynamic>
            ? FavouritePivot.fromJson(
                Map<String, dynamic>.from(json['pivot'] as Map),
              )
            : null,
      );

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

  String get localizedAddress {
    if (LocaleHelper.isArabic()) {
      return addressAr ?? address ?? '';
    }
    return address ?? addressAr ?? '';
  }

  String get localizedPhone {
    if (LocaleHelper.isArabic()) {
      return phoneAr ?? phone ?? '';
    }
    return phone ?? phoneAr ?? '';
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

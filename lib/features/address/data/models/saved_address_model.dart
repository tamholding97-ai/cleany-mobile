import 'package:Cleany/helper/locale_helper.dart';

/// Row from `GET /addresses` or `data` from `POST /addresses`.
class SavedAddressModel {
  const SavedAddressModel({
    this.id,
    this.userId,
    this.name,
    this.nameAr,
    this.phone,
    this.phoneAr,
    this.address,
    this.addressAr,
    this.city,
    this.cityAr,
    this.country,
    this.countryAr,
    this.state,
    this.stateAr,
    this.postalCode,
    this.postalCodeAr,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int? userId;
  final String? name;
  final String? nameAr;
  final String? phone;
  final String? phoneAr;
  final String? address;
  final String? addressAr;
  final String? city;
  final String? cityAr;
  final String? country;
  final String? countryAr;
  final String? state;
  final String? stateAr;
  final String? postalCode;
  final String? postalCodeAr;
  final String? latitude;
  final String? longitude;
  final String? createdAt;
  final String? updatedAt;

  static int? _int(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  factory SavedAddressModel.fromJson(Map<String, dynamic> json) {
    return SavedAddressModel(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      name: json['name']?.toString(),
      nameAr: json['name_ar']?.toString(),
      phone: json['phone']?.toString(),
      phoneAr: json['phone_ar']?.toString(),
      address: json['address']?.toString(),
      addressAr: json['address_ar']?.toString(),
      city: json['city']?.toString(),
      cityAr: json['city_ar']?.toString(),
      country: json['country']?.toString(),
      countryAr: json['country_ar']?.toString(),
      state: json['state']?.toString(),
      stateAr: json['state_ar']?.toString(),
      postalCode: json['postal_code']?.toString(),
      postalCodeAr: json['postal_code_ar']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  /// Single line for booking / checkout (prefers localized pieces).
  String get bookingAddressLine {
    final parts = <String>[
      localizedAddress,
      localizedCity,
      localizedCountry,
    ].where((e) => e.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  String get localizedName {
    if (LocaleHelper.isArabic()) {
      return nameAr ?? name ?? '';
    }
    return name ?? nameAr ?? '';
  }

  String get localizedAddress {
    if (LocaleHelper.isArabic()) {
      return addressAr ?? address ?? '';
    }
    return address ?? addressAr ?? '';
  }

  String get localizedCity {
    if (LocaleHelper.isArabic()) {
      return cityAr ?? city ?? '';
    }
    return city ?? cityAr ?? '';
  }

  String get localizedCountry {
    if (LocaleHelper.isArabic()) {
      return countryAr ?? country ?? '';
    }
    return country ?? countryAr ?? '';
  }

  String get localizedState {
    if (LocaleHelper.isArabic()) {
      return stateAr ?? state ?? '';
    }
    return state ?? stateAr ?? '';
  }

  String get localizedPostalCode {
    if (LocaleHelper.isArabic()) {
      return postalCodeAr ?? postalCode ?? '';
    }
    return postalCode ?? postalCodeAr ?? '';
  }
}

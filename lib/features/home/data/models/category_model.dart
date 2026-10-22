// To parse this JSON data, do
//
//     final getCategories = getCategoriesFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetCategories getCategoriesFromJson(String str) => GetCategories.fromJson(json.decode(str));

String getCategoriesToJson(GetCategories data) => json.encode(data.toJson());

class GetCategories {
    final int? id;
    final String? name;
    final String? nameAr;
    final int? isActive;
    final String? image;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    GetCategories({
        this.id,
        this.name,
        this.nameAr,
        this.isActive,
        this.image,
        this.createdAt,
        this.updatedAt,
    });

    factory GetCategories.fromJson(Map<String, dynamic> json) => GetCategories(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        isActive: json["is_active"],
        image: json["image"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "is_active": isActive,
        "image": image,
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

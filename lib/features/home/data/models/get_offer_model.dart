// To parse this JSON data, do
//
//     final getOfferModel = getOfferModelFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetOfferModel getOfferModelFromJson(String str) => GetOfferModel.fromJson(json.decode(str));

String getOfferModelToJson(GetOfferModel data) => json.encode(data.toJson());

class GetOfferModel {
    final int? id;
    final String? title;
    final String? titleAr;
    final String? description;
    final String? descriptionAr;
    final int? isActive;
    final String? imagePath;
    final int? companyId;
    final int? categoryId;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    GetOfferModel({
        this.id,
        this.title,
        this.titleAr,
        this.description,
        this.descriptionAr,
        this.isActive,
        this.imagePath,
        this.companyId,
        this.categoryId,
        this.createdAt,
        this.updatedAt,
    });

    factory GetOfferModel.fromJson(Map<String, dynamic> json) => GetOfferModel(
        id: json["id"],
        title: json["title"],
        titleAr: json["title_ar"]?.toString(),
        description: json["description"],
        descriptionAr: json["description_ar"]?.toString(),
        isActive: json["is_active"],
        imagePath: json["image_path"],
        companyId: json["company_id"],
        categoryId: json["category_id"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "title_ar": titleAr,
        "description": description,
        "description_ar": descriptionAr,
        "is_active": isActive,
        "image_path": imagePath,
        "company_id": companyId,
        "category_id": categoryId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

    String get localizedTitle {
      if (LocaleHelper.isArabic()) {
        return titleAr ?? title ?? '';
      }
      return title ?? titleAr ?? '';
    }

    String get localizedDescription {
      if (LocaleHelper.isArabic()) {
        return descriptionAr ?? description ?? '';
      }
      return description ?? descriptionAr ?? '';
    }
}

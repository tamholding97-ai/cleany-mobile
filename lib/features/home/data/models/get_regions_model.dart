// To parse this JSON data, do
//
//     final getRegionsModel = getRegionsModelFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

GetRegionsModel getRegionsModelFromJson(String str) => GetRegionsModel.fromJson(json.decode(str));

String getRegionsModelToJson(GetRegionsModel data) => json.encode(data.toJson());

class GetRegionsModel {
    final int? id;
    final String? name;
    final String? nameAr;
    final int? isActive;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    GetRegionsModel({
        this.id,
        this.name,
        this.nameAr,
        this.isActive,
        this.createdAt,
        this.updatedAt,
    });

    factory GetRegionsModel.fromJson(Map<String, dynamic> json) => GetRegionsModel(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        isActive: json["is_active"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "is_active": isActive,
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

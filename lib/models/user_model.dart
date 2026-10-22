
// To parse this JSON data, do
//
//     final userAuthResponseModel = userAuthResponseModelFromJson(jsonString);

import 'dart:convert';

import 'package:Cleany/helper/locale_helper.dart';

UserAuthResponseModel userAuthResponseModelFromJson(String str) => UserAuthResponseModel.fromJson(json.decode(str));

String userAuthResponseModelToJson(UserAuthResponseModel data) => json.encode(data.toJson());

class UserAuthResponseModel {
    final UserModel? user;
    final String? accessToken;
    final String? tokenType;

    UserAuthResponseModel({
        this.user,
        this.accessToken,
        this.tokenType,
    });

    factory UserAuthResponseModel.fromJson(Map<String, dynamic> json) {
      final inner = json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : null;
      Map<String, dynamic>? userMap;
      if (json['user'] is Map) {
        userMap = Map<String, dynamic>.from(json['user'] as Map);
      } else if (inner != null && inner['user'] is Map) {
        userMap = Map<String, dynamic>.from(inner['user'] as Map);
      }
      String? tok = json['access_token']?.toString() ??
          json['token']?.toString() ??
          json['accessToken']?.toString();
      if (tok == null && inner != null) {
        tok = inner['access_token']?.toString() ??
            inner['token']?.toString() ??
            inner['accessToken']?.toString();
      }
      return UserAuthResponseModel(
        user: userMap == null ? null : UserModel.fromJson(userMap),
        accessToken: tok,
        tokenType: (json['token_type'] ?? inner?['token_type'])?.toString(),
      );
    }

    Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "access_token": accessToken,
        "token_type": tokenType,
    };
}

class UserModel {
    final int? id;
    final String? name;
    final String? nameAr;
    final String? email;
    final String? emailAr;
    final String? phone;
    final String? phoneAr;
    final dynamic emailVerifiedAt;
    final String? role;
    final String? roleAr;
    final dynamic companyId;
    final int? isActive;
    final dynamic profilePhoto;
    final String? balance;
    final String? balanceAr;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    UserModel({
        this.id,
        this.name,
        this.nameAr,
        this.email,
        this.emailAr,
        this.phone,
        this.phoneAr,
        this.emailVerifiedAt,
        this.role,
        this.roleAr,
        this.companyId,
        this.isActive,
        this.profilePhoto,
        this.balance,
        this.balanceAr,
        this.createdAt,
        this.updatedAt,
    });

    factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json["id"],
        name: json["name"],
        nameAr: json["name_ar"]?.toString(),
        email: json["email"]?.toString(),
        emailAr: json["email_ar"]?.toString(),
        phone: json["phone"]?.toString(),
        phoneAr: json["phone_ar"]?.toString(),
        emailVerifiedAt: json["email_verified_at"],
        role: json["role"]?.toString(),
        roleAr: json["role_ar"]?.toString(),
        companyId: json["company_id"],
        isActive: json["is_active"],
        profilePhoto: json["profile_photo"],
        balance: _balanceFromJson(json),
        balanceAr: _balanceArFromJson(json),
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    /// API may send balance on user, as `wallet_balance`, or nested `wallet.balance`.
    static String? _balanceFromJson(Map<String, dynamic> json) {
      final wallet = json['wallet'];
      if (wallet is Map) {
        final b = wallet['balance'];
        if (b != null) return b.toString();
      }
      return json['balance']?.toString() ?? json['wallet_balance']?.toString();
    }

    static String? _balanceArFromJson(Map<String, dynamic> json) {
      final wallet = json['wallet'];
      if (wallet is Map) {
        final b = wallet['balance_ar'];
        if (b != null) return b.toString();
      }
      return json['balance_ar']?.toString() ??
          json['wallet_balance_ar']?.toString();
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "name_ar": nameAr,
        "email": email,
        "email_ar": emailAr,
        "phone": phone,
        "phone_ar": phoneAr,
        "email_verified_at": emailVerifiedAt,
        "role": role,
        "role_ar": roleAr,
        "company_id": companyId,
        "is_active": isActive,
        "profile_photo": profilePhoto,
        "balance": balance,
        "balance_ar": balanceAr,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

    String get localizedName {
      if (LocaleHelper.isArabic()) {
        return nameAr ?? name ?? '';
      }
      return name ?? nameAr ?? '';
    }

    String get localizedEmail {
      if (LocaleHelper.isArabic()) {
        return emailAr ?? email ?? '';
      }
      return email ?? emailAr ?? '';
    }

    String get localizedPhone {
      if (LocaleHelper.isArabic()) {
        return phoneAr ?? phone ?? '';
      }
      return phone ?? phoneAr ?? '';
    }

    String get localizedRole {
      if (LocaleHelper.isArabic()) {
        return roleAr ?? role ?? '';
      }
      return role ?? roleAr ?? '';
    }

    String get localizedBalance {
      if (LocaleHelper.isArabic()) {
        return balanceAr ?? balance ?? '';
      }
      return balance ?? balanceAr ?? '';
    }
}

class PreAuthResponseModel {
  final String message;
  final String? messageAr;
  final int debugCode;
  final PreAuthUser data;

  PreAuthResponseModel({
    required this.message,
    this.messageAr,
    required this.debugCode,
    required this.data,
  });

  factory PreAuthResponseModel.fromJson(Map<String, dynamic> json) {
    return PreAuthResponseModel(
      message: json['message']?.toString() ?? '',
      messageAr: json['message_ar']?.toString(),
      debugCode: json['debug_code'] ?? 0,
      data: PreAuthUser.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "message": message,
      "message_ar": messageAr,
      "debug_code": debugCode,
      "data": data.toJson(),
    };
  }

  String get localizedMessage {
    if (LocaleHelper.isArabic()) {
      return messageAr ?? message;
    }
    return message;
  }
}

class PreAuthUser {
  final int id;
  final String uuid;
  final String name;
  final String? nameAr;
  final String phone;
  final String? phoneAr;
  final int status;
  final int code;
  final String createdAt;
  final String updatedAt;
  final String profilePictureUrl;

  PreAuthUser({
    required this.id,
    required this.uuid,
    required this.name,
    this.nameAr,
    required this.phone,
    this.phoneAr,
    required this.status,
    required this.code,
    required this.createdAt,
    required this.updatedAt,
    required this.profilePictureUrl,
  });

  factory PreAuthUser.fromJson(Map<String, dynamic> json) {
    return PreAuthUser(
      id: json['id'] ?? 0,
      uuid: json['uuid'] ?? '',
      name: json['name'] ?? '',
      nameAr: json['name_ar']?.toString(),
      phone: json['phone'] ?? '',
      phoneAr: json['phone_ar']?.toString(),
      status: json['status'] ?? 0,
      code: json['code'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      profilePictureUrl: json['profile_picture_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "uuid": uuid,
      "name": name,
      "name_ar": nameAr,
      "phone": phone,
      "phone_ar": phoneAr,
      "status": status,
      "code": code,
      "created_at": createdAt,
      "updated_at": updatedAt,
      "profile_picture_url": profilePictureUrl,
    };
  }

  String get localizedName {
    if (LocaleHelper.isArabic()) {
      return nameAr ?? name;
    }
    return name;
  }

  String get localizedPhone {
    if (LocaleHelper.isArabic()) {
      return phoneAr ?? phone;
    }
    return phone;
  }
}

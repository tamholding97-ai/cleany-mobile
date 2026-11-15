import '../../../../core/utils/qatar_phone.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    super.profilePhoto,
    super.role,
    super.balance,
    super.isActive,
    super.isEmailVerified,
    super.isPhoneVerified,
    super.hasPassword,
    super.mustChangePassword,
    super.legalPending,
  });

  /// The API's `Profile` (`GET /profile`, `member` in a sign-in's answer).
  /// Also reads the cache [toJson] wrote.
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: '${json['id'] ?? ''}',
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    // Shown as `+974 5512 3456` (the API sends `+97455123456`).
    phone: json['phone'] == null
        ? null
        : normQatarMobile(json['phone']) ?? json['phone'].toString(),
    profilePhoto: json['profilePhoto']?.toString(),
    isActive: (json['status'] ?? 'active') == 'active',
    isEmailVerified: json['emailVerified'] == true,
    isPhoneVerified: json['phoneVerified'] == true,
    hasPassword: json['hasPassword'] != false,
    mustChangePassword: json['mustChangePassword'] == true,
    legalPending: [
      for (final p
          in json['legalPending'] is List
              ? json['legalPending'] as List
              : const [])
        if (p is Map)
          PendingLegal(
            kind: '${p['kind']}',
            version: int.tryParse('${p['version']}') ?? 0,
          ),
    ],
  );

  /// A cache copy, in the API's own shape.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email.isEmpty ? null : email,
    'phone': phone,
    'profilePhoto': ?profilePhoto,
    'status': isActive ? 'active' : 'deactivated',
    'emailVerified': isEmailVerified,
    'phoneVerified': isPhoneVerified,
    'hasPassword': hasPassword,
    'mustChangePassword': mustChangePassword,
    'legalPending': [
      for (final p in legalPending) {'kind': p.kind, 'version': p.version},
    ],
  };
}

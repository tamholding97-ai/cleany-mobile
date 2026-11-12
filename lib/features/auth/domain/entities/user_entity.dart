import 'package:equatable/equatable.dart';

/// A Terms of use / Privacy policy version the member still has to accept
/// (`legalPending` on `GET /profile`).
class PendingLegal extends Equatable {
  const PendingLegal({required this.kind, required this.version});

  /// `terms` or `privacy`.
  final String kind;
  final int version;

  @override
  List<Object?> get props => [kind, version];
}

/// The signed-in member, from the Cleany API (`GET /profile`).
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profilePhoto,
    this.role,
    this.balance = 0,
    this.isActive = true,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.hasPassword = true,
    this.mustChangePassword = false,
    this.twoFactorEnabled = false,
    this.legalPending = const [],
  });

  /// A uuid from the API; the sample's members are `1`, `2`...
  final String id;
  final String name;

  /// Empty for a member who signed up with a mobile number.
  final String email;
  final String? phone;
  final String? profilePhoto;
  final String? role;

  /// Wallet balance.
  final num balance;
  final bool isActive;

  /// A code sent to the email was entered (or Google confirmed it).
  final bool isEmailVerified;

  /// A code sent to the mobile was entered.
  final bool isPhoneVerified;

  /// False for Google / Apple-only accounts: deleting the account then
  /// needs no password, and changing it isn't offered.
  final bool hasPassword;

  /// Signed in with a temporary password from an admin.
  final bool mustChangePassword;
  final bool twoFactorEnabled;

  /// Not empty: show these documents and accept them first.
  final List<PendingLegal> legalPending;

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    profilePhoto,
    role,
    balance,
    isActive,
    isEmailVerified,
    isPhoneVerified,
    hasPassword,
    mustChangePassword,
    twoFactorEnabled,
    legalPending,
  ];
}

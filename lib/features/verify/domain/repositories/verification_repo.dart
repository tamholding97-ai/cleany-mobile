import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';

abstract class VerificationRepo {
  String get title;

  String get type;

  String get sendTo;

  /// When non-null, verify uses POST auth/verify-otp with userId + code (post-register flow).
  String? get userId => null;

  /// Set after successful verify for the post-register OTP flow when the API returns session data.
  UserAuthResponseModel? get pendingVerifiedAuth => null;

  Future<Either<Failure, bool>> verify(String code, {String? emailOrPhone});

  Future<Either<Failure, bool>> resend();

  Future<Either<Failure, bool>> send();
}

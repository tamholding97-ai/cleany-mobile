import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';
import '../../domain/repositories/verification_repo.dart';
import '../data_sources/verification_data_source.dart';

/// Repo for POST auth/send-otp + auth/verify-otp after registration.
class AuthVerifyOtpRepoImpl extends VerificationRepo {
  final AuthVerifyOtpDataSource dataSource;
  @override
  final String sendTo;
  @override
  final String userId;

  AuthVerifyOtpRepoImpl({
    required this.dataSource,
    required this.sendTo,
    required this.userId,
  });

  UserAuthResponseModel? _pendingVerifiedAuth;

  @override
  UserAuthResponseModel? get pendingVerifiedAuth => _pendingVerifiedAuth;

  @override
  Future<Either<Failure, bool>> verify(String code, {String? emailOrPhone}) async {
    try {
      _pendingVerifiedAuth = await dataSource.verify(sendTo, code);
      return const Right(true);
    } catch (e) {
      _pendingVerifiedAuth = null;
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> resend() async {
    return send();
  }

  @override
  Future<Either<Failure, bool>> send() async {
    try {
      await dataSource.sendOtp(sendTo);
      return const Right(true);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  String get title => "Verify OTP";

  @override
  String get type => "your phone";
}

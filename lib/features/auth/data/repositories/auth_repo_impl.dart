import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart' show Either, Left, Right, Unit, unit;
import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';
import '../../domain/entities/create_account_params.dart';
import '../../domain/entities/password_reset_entities.dart';
import '../../domain/entities/update_account_params.dart';
import '../../domain/repositories/auth_repo.dart';
import '../data_sources/auth_data_source.dart';

class AuthRepoImpl extends AuthRepo {
  final AuthDataSource dataSource;

  AuthRepoImpl(this.dataSource);

  @override
  Future<Either<Failure, UserAuthResponseModel>> login(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.login(data);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> register(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.register(data);
      return Right(res);
    } catch (e) {
      print(e);
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> createAccount(
      CreateAccountParams params) async {
    try {
      final res = await dataSource.createAccount(params);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserModel>> getMyProfile() async {
    try {
      final res = await dataSource.getMyProfile();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserModel>> updateAccount(
      UpdateAccountParams params) async {
    try {
      final res = await dataSource.updateAccount(params);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> logOut() async {
    try {
      final res = await dataSource.logOut();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAccount() async {
    try {
      final res = await dataSource.deleteAccount();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> updateFcmToken(String fcmToken) async {
    try {
      final res = await dataSource.updateFcmToken(fcmToken);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, PasswordResetOtpResult>> sendPasswordResetOtp(
    String email,
  ) async {
    try {
      final res = await dataSource.sendPasswordResetOtp(email);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      if (e is StateError) {
        return Left(ServerFailure(e.message));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> resetPassword(ResetPasswordParams params) async {
    try {
      await dataSource.resetPassword(params);
      return const Right(unit);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      if (e is StateError) {
        return Left(ServerFailure(e.message));
      }
      return Left(GeneralError(e));
    }
  }
}

import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/notifications/data/datasources/notifications_data_source.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:Cleany/features/notifications/domain/repositories/notifications_repo.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  NotificationsRepoImpl({required this.dataSource});

  final NotificationsDataSource dataSource;

  @override
  Future<Either<Failure, NotificationsListPage>> getNotifications(
      {int page = 1}) async {
    try {
      final pageData = await dataSource.getNotifications(page: page);
      return Right(pageData);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, void>> markNotificationRead(int id) async {
    try {
      await dataSource.markNotificationRead(id);
      return const Right(null);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, void>> markAllNotificationsRead() async {
    try {
      await dataSource.markAllNotificationsRead();
      return const Right(null);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }
}

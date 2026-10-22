import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:fpdart/fpdart.dart';

abstract class NotificationsRepo {
  Future<Either<Failure, NotificationsListPage>> getNotifications({int page = 1});
  Future<Either<Failure, void>> markNotificationRead(int id);
  Future<Either<Failure, void>> markAllNotificationsRead();
}

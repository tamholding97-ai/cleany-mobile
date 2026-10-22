import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:Cleany/features/notifications/domain/repositories/notifications_repo.dart';
import 'package:fpdart/fpdart.dart';

class FetchNotificationsParams {
  const FetchNotificationsParams({this.page = 1});

  final int page;
}

class FetchNotificationsUseCase
    extends UseCaseParam<NotificationsListPage, FetchNotificationsParams> {
  FetchNotificationsUseCase({required this.repo});

  final NotificationsRepo repo;

  @override
  Future<Either<Failure, NotificationsListPage>> call(
      FetchNotificationsParams params) {
    return repo.getNotifications(page: params.page);
  }
}

class MarkNotificationReadUseCase extends UseCaseParam<void, int> {
  MarkNotificationReadUseCase({required this.repo});

  final NotificationsRepo repo;

  @override
  Future<Either<Failure, void>> call(int notificationId) {
    return repo.markNotificationRead(notificationId);
  }
}

class MarkAllNotificationsReadUseCase extends UseCaseNoParam<void> {
  MarkAllNotificationsReadUseCase({required this.repo});

  final NotificationsRepo repo;

  @override
  Future<Either<Failure, void>> call() {
    return repo.markAllNotificationsRead();
  }
}

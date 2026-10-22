import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';

abstract class NotificationsDataSource {
  Future<NotificationsListPage> getNotifications({int page = 1});
  Future<void> markNotificationRead(int id);
  Future<void> markAllNotificationsRead();
}

class NotificationsDataSourceImpl implements NotificationsDataSource {
  NotificationsDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<NotificationsListPage> getNotifications({int page = 1}) async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.notifications,
      queryParameters: <String, dynamic>{'page': page},
      returnDataOnly: false,
    );
    return NotificationsListPage.fromResponse(res);
  }

  @override
  Future<void> markNotificationRead(int id) async {
    await apiService.patch<Map<String, dynamic>>(
      url: '${ApiPath.notifications}/$id/read',
      requestBody: <String, dynamic>{},
      returnDataOnly: false,
    );
  }

  @override
  Future<void> markAllNotificationsRead() async {
    await apiService.post<Map<String, dynamic>>(
      url: ApiPath.notificationsReadAll,
      requestBody: <String, dynamic>{},
      returnDataOnly: false,
    );
  }
}

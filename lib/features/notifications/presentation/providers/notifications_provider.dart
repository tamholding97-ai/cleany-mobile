import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:Cleany/features/notifications/domain/use_cases/notifications_use_cases.dart';
import 'package:Cleany/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchNotificationsProvider =
    FutureProvider.autoDispose<NotificationsListPage>((ref) async {
  final token = dataManager.getToken()?.toString().trim();
  if (token == null || token.isEmpty) {
    return NotificationsListPage.empty();
  }
  final res = await getIt<FetchNotificationsUseCase>()
      .call(const FetchNotificationsParams(page: 1));
  return res.fold((l) => throw l, (r) => r);
});

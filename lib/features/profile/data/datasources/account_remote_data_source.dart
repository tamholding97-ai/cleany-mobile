import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/account_entities.dart';

/// The account calls beyond sign-in: notification switches, devices,
/// password, contact changes and deleting the account. All need the
/// member's token.
class AccountRemoteDataSource {
  AccountRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  static List<NotificationSwitch> _switches(dynamic json) => [
    for (final x in ((json as Map)['items'] as List?) ?? const [])
      if (x is Map)
        NotificationSwitch(
          key: '${x['key']}',
          title: x['title']?.toString() ?? '${x['key']}',
          description: x['description']?.toString() ?? '',
          enabled: x['enabled'] != false,
          locked: x['locked'] == true,
        ),
  ];

  /// `GET /notifications/settings`.
  Future<List<NotificationSwitch>> notificationSettings() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.notificationSettings),
    fromJson: _switches,
  );

  /// `PATCH /notifications/settings`: answers the whole list.
  Future<List<NotificationSwitch>> setNotificationSetting(
    String key,
    bool enabled,
  ) => _dioClient.unwrap(
    () => _dioClient.patch(
      ApiEndpoints.notificationSettings,
      data: {'key': key, 'enabled': enabled},
    ),
    fromJson: _switches,
  );

  /// `GET /devices`: the member's devices that can get notifications.
  Future<List<AccountDevice>> devices() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.devices),
    fromJson: (json) => [
      for (final d in json as List)
        if (d is Map)
          AccountDevice(
            id: '${d['id']}',
            name: switch (d['platform']) {
              'ios' => 'iPhone',
              'android' => 'Android',
              final other => '${other ?? ''}',
            },
            city: '',
            current: d['current'] == true,
            appVersion: d['appVersion']?.toString(),
            lastSeenAt: DateTime.tryParse('${d['lastSeenAt']}'),
          ),
    ],
  );

  /// `POST /auth/change-password`. Other devices are signed out.
  Future<void> changePassword({
    required String current,
    required String next,
  }) => _dioClient.unwrapVoid(
    () => _dioClient.post(
      ApiEndpoints.changePassword,
      data: {'currentPassword': current, 'newPassword': next},
    ),
  );

  /// `DELETE /profile`: the account is deleted now.
  Future<void> deleteAccount({String? password, String? reason}) =>
      _dioClient.unwrapVoid(
        () => _dioClient.delete(
          ApiEndpoints.profile,
          data: {
            'confirm': true,
            'password': ?password,
            if (reason != null && reason.trim().isNotEmpty)
              'reason': reason.trim(),
          },
        ),
      );

  /// `POST /profile/email` or `/profile/phone`: a code to the new one.
  Future<ContactCodeSent> requestContactChange({
    required bool email,
    required String value,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      email ? ApiEndpoints.profileEmail : ApiEndpoints.profilePhone,
      data: {email ? 'email' : 'phone': value},
    ),
    fromJson: (json) {
      final m = json as Map;
      return ContactCodeSent(
        destination: m['destination']?.toString() ?? value,
        resendAfterSeconds: int.tryParse('${m['resendAfterSeconds']}') ?? 60,
      );
    },
  );

  /// `POST /profile/email/resend`: the sign-up email's confirmation again.
  /// Asked within a minute, nothing goes (`emailSent: false`) and
  /// `resendAfterSeconds` says how long to wait.
  Future<ContactCodeSent> resendEmailConfirmation() => _dioClient.unwrap(
    () => _dioClient.post(ApiEndpoints.profileEmailResend),
    fromJson: (json) {
      final m = json as Map;
      return ContactCodeSent(
        destination: m['destination']?.toString() ?? '',
        resendAfterSeconds: int.tryParse('${m['resendAfterSeconds']}') ?? 60,
        sent: m['emailSent'] != false,
      );
    },
  );

  /// `POST /profile/email/verify { code }`: the code in the sign-up email
  /// (24 hours). Answers the profile with `emailVerified: true`.
  Future<UserModel> confirmAccountEmail(String code) => _dioClient.unwrap(
    () =>
        _dioClient.post(ApiEndpoints.profileEmailVerify, data: {'code': code}),
    fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
  );

  /// `POST /profile/email/verify` or `/profile/phone/verify`.
  Future<UserModel> confirmContactChange({
    required bool email,
    required String value,
    required String code,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      email ? ApiEndpoints.profileEmailVerify : ApiEndpoints.profilePhoneVerify,
      data: {email ? 'email' : 'phone': value, 'code': code},
    ),
    fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
  );
}

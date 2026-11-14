import '../../../../core/network/paged.dart';
import '../../../../core/network/api_result.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/account_entities.dart';

/// The prototype's `account`, beyond what `AuthRepository` holds.
abstract interface class AccountRepository {
  Future<ApiResult<AccountData>> me();

  Future<ApiResult<AccountData>> setPrefs(AccountPrefs prefs);

  /// Fails with `bad_password`, or validation on `next` under 8 characters.
  Future<ApiResult<void>> changePassword({
    required String current,
    required String next,
  });

  Future<ApiResult<AccountData>> signOutOthers();

  Future<ApiResult<AccountData>> requestDeletion();

  Future<ApiResult<AccountData>> cancelDeletion();

  /// Turns one of the API's notification switches on or off; answers the
  /// account with the whole new list.
  Future<ApiResult<AccountData>> setSwitch(String key, bool enabled);

  /// Deletes the account now (`DELETE /profile`) and clears the session
  /// locally. [password] is required when the member has one; fails with
  /// `bad_password` or `password_required`.
  Future<ApiResult<void>> deleteAccount({String? password, String? reason});

  /// Sends a code to a new email ([email]) or mobile; nothing changes
  /// until [confirmContactChange].
  Future<ApiResult<ContactCodeSent>> requestContactChange({
    required bool email,
    required String value,
  });

  /// The code that went to [value]: saves it on the account and answers
  /// the updated member.
  Future<ApiResult<UserEntity>> confirmContactChange({
    required bool email,
    required String value,
    required String code,
  });

  /// The account's email not confirmed yet (given at sign-up): a new
  /// confirmation email (`POST /profile/email/resend`). Within a minute
  /// nothing is sent ([ContactCodeSent.sent] false).
  Future<ApiResult<ContactCodeSent>> resendEmailConfirmation();

  /// That email's 6-digit code (`POST /profile/email/verify { code }`):
  /// answers the member with the email confirmed.
  Future<ApiResult<UserEntity>> confirmAccountEmail(String code);
}

/// The saved addresses, as this feature shows them.
abstract interface class SavedAddressesSource {
  /// Fires after any change.
  Stream<void> get changes;

  /// The member's addresses, the default first.
  Future<List<SavedAddress>> list();
}

/// Seam: the bookings and payments behind requests, ratings, receipts and
/// notifications, until the bookings feature's repository can be connected
/// through `accountBookingsSourceProvider`.
abstract interface class AccountBookingsSource {
  Future<List<AccountBooking>> bookings();

  /// Without `void` payments, newest first.
  Future<List<AccountPayment>> payments();

  /// [payments] one page at a time (`GET /payments?page=`).
  Future<ApiResult<Paged<AccountPayment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  });

  /// `bookings.submitReview`: fails with `not_completed` or
  /// `already_reviewed`.
  Future<ApiResult<void>> submitReview(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
  });
}

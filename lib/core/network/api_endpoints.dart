/// Every Cleany API path, relative to `API_BASE_URL`
/// (`https://app-api.cleany.qa/api/v1`, see `docs/api/app-api.openapi.json`).
/// Data sources use these instead of inline strings, so a path lives in
/// exactly one place.
abstract final class ApiEndpoints {
  // ---- auth (no Bearer, except change-password) ----
  /// Sign up, step 1: name, `email` or `phone`, password → a code.
  static const register = '/auth/register';

  /// Sign up, step 2: the code → tokens and the member.
  static const registerVerify = '/auth/register/verify';
  static const login = '/auth/login';

  /// Sign in with a code: send it, then verify it.
  static const otpSend = '/auth/otp/send';
  static const otpVerify = '/auth/otp/verify';
  static const google = '/auth/google';
  static const apple = '/auth/apple';

  /// Body `refreshToken`: new tokens; the old refresh token stops working.
  static const refresh = '/auth/refresh';

  /// Body `refreshToken`: ends this device's sign-in. Always succeeds.
  static const logout = '/auth/logout';

  /// Forgot password: send a code, check it, then set the new password.
  static const forgotPassword = '/auth/forgot-password';
  static const forgotPasswordVerify = '/auth/forgot-password/verify';
  static const resetPassword = '/auth/reset-password';

  /// Bearer: `currentPassword`, `newPassword`.
  static const changePassword = '/auth/change-password';

  // ---- device & app ----
  /// Bearer: `fcmToken` (needs `X-Device-Id` and `X-Platform`).
  static const devicesRegister = '/devices/register';

  /// Bearer: the member's devices that can receive notifications.
  static const devices = '/devices';
  static const appVersion = '/app/version';
  static const appErrors = '/app/errors';

  // ---- catalogue (public) ----
  static const catalog = '/catalog';
  static String catalogCategory(String key) => '/catalog/$key';
  static const bookingForm = '/booking/form';
  static const companies = '/companies';
  static String company(String id) => '/companies/$id';

  /// Query: `company`, `types`, `hours`, `teamSize`, `from`, `days`.
  static const availability = '/availability';

  /// POST: the price of a visit with one company (sign-in optional).
  static const estimate = '/estimate';

  // ---- bookings ----
  /// POST: send the booking form; GET (Bearer): a page of the member's.
  static const bookings = '/bookings';
  static String booking(String id) => '/bookings/$id';
  static String bookingVisitApprove(String id) => '/bookings/$id/visit/approve';
  static String bookingVisitDecline(String id) => '/bookings/$id/visit/decline';
  static String bookingQuoteAccept(String id) => '/bookings/$id/quote/accept';
  static String bookingQuoteDecline(String id) => '/bookings/$id/quote/decline';
  static String bookingPolicy(String id) => '/bookings/$id/policy';
  static String bookingReschedule(String id) => '/bookings/$id/reschedule';
  static String bookingCancelRequest(String id) =>
      '/bookings/$id/cancel-request';

  // ---- help, notifications, profile, legal ----
  /// Public: the FAQs and the Contact Support screen.
  static const support = '/support';

  /// Bearer: `type` (issue / improvement / general) and `message`.
  static const feedback = '/feedback';

  /// Bearer: the inbox (`page`, `pageSize`, `unreadOnly`).
  static const notifications = '/notifications';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const notificationsReadAll = '/notifications/read-all';

  /// GET the switches; PATCH `{key, enabled}` one of them.
  static const notificationSettings = '/notifications/settings';

  /// GET the member; PATCH the name; DELETE the account.
  static const profile = '/profile';
  static const profilePhone = '/profile/phone';
  static const profilePhoneVerify = '/profile/phone/verify';
  static const profileEmail = '/profile/email';
  static const profileEmailVerify = '/profile/email/verify';

  /// The sign-up email's confirmation again (a new code and button).
  static const profileEmailResend = '/profile/email/resend';

  /// `terms` or `privacy`; public.
  static String legal(String kind) => '/legal/$kind';
  static const legalStatus = '/legal/status';
  static const legalAccept = '/legal/accept';

  // ---- app config (public) ----
  /// Home's categories (order, visible), the next free times pop-up's
  /// rules and the Shop switches, as the dashboard sets them.
  static const appConfig = '/app/config';

  // ---- shop ----
  /// Public: `open`, the categories, a page of products, the delivery money.
  static const shop = '/shop';

  /// The shops (C-item, not live yet): a 404 means one shop.
  static const shopStores = '/shop/stores';

  /// Shops and products across the shops (not live yet).
  static const shopSearch = '/shop/search';
  static String shopProduct(String id) => '/shop/products/$id';

  /// Signed in, or a guest with `X-Device-Id`: GET the cart, POST
  /// `{productId, qty}` (0 takes it out).
  static const shopCart = '/shop/cart';

  /// The windows of the next 7 days, `standard`, and (signed in) `visit`.
  static const shopDelivery = '/shop/delivery';

  /// The cart's totals for a `delivery`.
  static const shopQuote = '/shop/quote';

  /// GET (Bearer) the orders; POST places one (`Idempotency-Key`).
  static const shopOrders = '/shop/orders';
  static String shopOrder(String id) => '/shop/orders/$id';
  static String shopOrderTrack(String id) => '/shop/orders/$id/track';
  static String shopOrderCancel(String id) => '/shop/orders/$id/cancel';
  static String shopOrderBuyAgain(String id) => '/shop/orders/$id/buy-again';

  /// Cleany Mart: the Shop page in one read.
  static const shopMart = '/shop/mart';

  /// A ticket for the live updates (Socket.IO).
  static const shopLive = '/shop/live';
  static String shopOrderReturns(String id) => '/shop/orders/$id/returns';
  static const shopReturns = '/shop/returns';
  static const shopReturnReasons = '/shop/returns/reasons';
  static String shopReturn(String id) => '/shop/returns/$id';
  static String shopReturnEscalate(String id) => '/shop/returns/$id/escalate';
  static String shopReturnCancel(String id) => '/shop/returns/$id/cancel';

  // ---- saved addresses (Bearer) ----
  static const addresses = '/addresses';
  static String address(String id) => '/addresses/$id';

  // ---- reviews, receipts, payments ----
  /// Bearer: `{rating, tags, comment}`, once, within 30 days.
  static String bookingReview(String id) => '/bookings/$id/review';
  static String bookingReceipt(String id) => '/bookings/$id/receipt';

  /// The request's photos and videos (`multipart/form-data`, `files`).
  static String bookingFiles(String id) => '/bookings/$id/files';
  static const payments = '/payments';

  /// Public: the published reviews, `average`, `count`, `spread`.
  static String companyReviews(String id) => '/companies/$id/reviews';
  static const companiesNearby = '/companies/nearby';

  // ---- search ----
  static const search = '/search';
  static const searchHome = '/search/home';
  static const searchSuggest = '/search/suggest';
  static const searchTrending = '/search/trending';
  static const searchRecent = '/search/recent';
  static String searchRecentOne(String id) => '/search/recent/$id';
  static const searchRecentlyViewed = '/search/recently-viewed';

  // ---- support requests (Bearer) ----
  static const supportRequests = '/support-requests';
  static String supportRequest(String id) => '/support-requests/$id';
  static String supportRequestMessages(String id) =>
      '/support-requests/$id/messages';
  static String supportRequestPhoto(String id, String photoId) =>
      '/support-requests/$id/photos/$photoId';

  // ---- offers & news (public; signed in adds `unseen`) ----
  static const updates = '/updates';
  static const updatesSeen = '/updates/seen';
}

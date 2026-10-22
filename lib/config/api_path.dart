abstract class ApiPath {
  ApiPath._();

  static const baseurl = "https://api.cleany.qa/api/v1/app/";
  static const uploadPath = 'https://api.cleany.qa/api/v1/app/';
  static const sharePath = 'https://api.cleany.qa/api/v1/app/';

  static const login = 'auth/login';
  static const register = 'auth/register';
  /// Multipart form-data: name, email, password, phone, `fcm_token`; optional `profile_photo` (file).
  static const createAccount = 'auth/create-account';
  /// Multipart form-data: name, email, phone, password (optional).
  static const updateAccount = 'auth/update-account';
  static const profile = 'auth/me';
  static const logout = 'auth/logout';
  /// POST JSON (Bearer): register device token for push notifications.
  static const updateFcmToken = 'auth/update-fcm-token';
  /// POST with Bearer token; removes the authenticated user account on the server.
  static const deleteAccount = 'auth/delete-account';
  /// POST JSON (no auth): body `email`, `otp` — post-register verification (Cleany QA).
  static const checkOtp = 'auth/check-otp';
  /// Legacy phone/code verification (if backend exposes it).
  static const verifyOtp = 'auth/verify-otp';
  /// POST JSON (no auth): body `email` (Cleany QA).
  static const sendOtp = 'auth/send-otp';
  static const resendOtp = 'auth/resend-otp';
  /// POST `x-www-form-urlencoded`: `email`, `password`, `otp`.
  static const resetPassword = 'auth/reset-password';

  static const categories = 'categories';
  static const companies = 'companies';
  static const offer='offers';
  static const regions='regions';
  static const orders='booking';
  /// GET live driver location for a booking: `tracking/{bookingId}`.
  static String tracking(int bookingId) => 'tracking/$bookingId';
  static const checkout = 'checkout';
  /// POST JSON (Bearer): validate coupon — response carries discount % in `data`.
  static const couponCheck = 'coupon/check';
  static const createLinkPayment = 'create-link-payment';
  /// GET list of wallet transactions (optional query: status, type, …).
  static const transaction = 'transaction';

  /// GET saved companies (Bearer).
  static const favourites = 'favourites';
  /// POST form-data: `company` = company id (toggle add/remove).
  static const favouritesToggle = 'favourites/toggle';

  /// GET list (optional query: `page`).
  static const notifications = 'notifications';
  /// POST mark all as read.
  static const notificationsReadAll = 'notifications/read-all';

  /// Public support channels — optional **GET** returning `{ data: { email, phone | whatsapp_* } }`.
  /// Current QA route also exposes **POST** JSON for sending a contact message (`email`, `phone`, `message`).
  static const contact = 'contact';

  /// GET list / POST create (form url-encoded): name, phone, address, city, country, latitude, longitude, postal_code.
  static const addresses = 'addresses';
}

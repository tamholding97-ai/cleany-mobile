/// Values used when `GET …/contact` is missing or omits fields.
///
/// QA currently registers `contact` as **POST-only** (form submit). Until the backend
/// exposes **GET** returning `{ "data": { "email": "...", "phone": "..." } }`, these
/// defaults fill gaps so the popup still opens.
abstract class SupportContactFallback {
  SupportContactFallback._();

  /// Voice / SMS digits when API omits `type: phone` (optional).
  static const String phoneDigits = '';

  /// WhatsApp digits or URL fallback when API omits `type: whatsapp`.
  static const String whatsappPhoneDigits = '';

  static const String supportEmail = 'support@cleany.qa';
}

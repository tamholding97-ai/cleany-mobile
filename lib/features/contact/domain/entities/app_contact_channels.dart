class AppContactChannels {
  const AppContactChannels({
    required this.supportEmail,
    required this.supportPhone,
    required this.whatsappRaw,
  });

  final String? supportEmail;

  /// Voice call (`tel:`), from API `type: phone`.
  final String? supportPhone;

  /// URL (`https://wa.me/…`) or digits — from API `type: whatsapp`.
  final String? whatsappRaw;

  bool get hasAny =>
      (supportEmail != null && supportEmail!.trim().isNotEmpty) ||
      (supportPhone != null && supportPhone!.trim().isNotEmpty) ||
      (whatsappRaw != null && whatsappRaw!.trim().isNotEmpty);
}

import 'package:url_launcher/url_launcher.dart';

/// Links the app opens from the API (directions, store pages, catalogues):
/// web pages only — never `javascript:`, `data:`, `file:` or `intent:`,
/// which on the web could run script and on a phone reach other apps.
const _webSchemes = {'https', 'http'};

/// Opens [url] when it's a web link ([extraSchemes] for the rare others,
/// e.g. `otpauth` for the authenticator); otherwise does nothing.
/// Answers whether it opened.
Future<bool> safeLaunch(
  String? url, {
  LaunchMode mode = LaunchMode.externalApplication,
  Set<String> extraSchemes = const {},
  String? webOnlyWindowName,
}) async {
  final uri = url == null ? null : Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return false;
  final scheme = uri.scheme.toLowerCase();
  if (!_webSchemes.contains(scheme) && !extraSchemes.contains(scheme)) {
    return false;
  }
  try {
    return await launchUrl(
      uri,
      mode: mode,
      webOnlyWindowName: webOnlyWindowName,
    );
  } catch (_) {
    return false;
  }
}

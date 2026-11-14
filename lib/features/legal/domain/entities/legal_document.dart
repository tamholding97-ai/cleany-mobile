/// The Terms of use or the Privacy policy (`GET /legal/{kind}`), in the
/// app's language.
class LegalDocument {
  const LegalDocument({
    required this.kind,
    required this.version,
    required this.title,
    required this.body,
    this.requiresAcceptance = false,
    this.publishedAt,
    this.url,
  });

  /// The page on the website (`url`; the stores' privacy policy link).
  final String? url;

  /// `terms` or `privacy`.
  final String kind;

  /// Goes up by one with every published change.
  final int version;
  final String title;

  /// Plain text: paragraphs separated by blank lines (may use simple
  /// Markdown).
  final String body;
  final bool requiresAcceptance;
  final DateTime? publishedAt;

  factory LegalDocument.fromJson(Map<dynamic, dynamic> json) => LegalDocument(
    kind: '${json['kind']}',
    version: int.tryParse('${json['version']}') ?? 0,
    title: json['title']?.toString() ?? '',
    body: json['body']?.toString() ?? '',
    requiresAcceptance: json['requiresAcceptance'] == true,
    publishedAt: DateTime.tryParse('${json['publishedAt']}'),
    url: '${json['url'] ?? ''}'.startsWith('http') ? '${json['url']}' : null,
  );
}

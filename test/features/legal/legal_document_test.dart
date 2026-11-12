import 'dart:convert';

import 'package:cleany/features/legal/domain/entities/legal_document.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads GET /legal/{kind} as the live API answered it', () {
    final d = LegalDocument.fromJson(
      jsonDecode(
        '{"kind":"terms","version":1,"title":"Terms of use","body":"Replace this text with your terms of use before the app goes live.","requiresAcceptance":true,"publishedAt":"2026-11-11T14:01:25.948Z"}',
      ) as Map,
    );
    expect(d.kind, 'terms');
    expect(d.version, 1);
    expect(d.title, 'Terms of use');
    expect(d.requiresAcceptance, isTrue);
    expect(d.publishedAt, DateTime.utc(2026, 11, 11, 14, 1, 25, 948));
  });
}

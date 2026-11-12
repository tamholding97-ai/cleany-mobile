import 'dart:convert';

import 'package:cleany/features/support/data/datasources/help_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// `GET /support` as the live API answered it (2026-11-11).
const _live =
    '{"faqs":[{"id":"0b6f3c5e-1d2a-4f7b-9c8e-2a1b3c4d5e6f","question":"How do I change my password?","answer":"Open Profile → Security → Change password."}],"contact":{"title":"We\'re here to help","text":"Questions about your account or the app? Write to us and we\'ll get back to you by email.","email":"support@cleany.qa","tips":["Write from the email on your account.","Tell us what happened and when.","Attach a screenshot if something looks wrong."]}}';

void main() {
  test('reads the FAQs and the contact screen', () {
    final h = helpFromJson(jsonDecode(_live) as Map);
    expect(h.faqs.single.question, 'How do I change my password?');
    expect(h.faqs.single.answer, startsWith('Open Profile'));
    expect(h.contact!.email, 'support@cleany.qa');
    expect(h.contact!.tips, hasLength(3));
    expect(h.contact!.title, "We're here to help");
  });

  test('no FAQs and no contact', () {
    final h = helpFromJson({'faqs': <dynamic>[], 'contact': null});
    expect(h.faqs, isEmpty);
    expect(h.contact, isNull);
  });
}

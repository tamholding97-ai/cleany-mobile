import 'dart:convert';

import 'package:cleany/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

String _jwt(int exp) =>
    'h.${base64Url.encode(utf8.encode(jsonEncode({'exp': exp}))).replaceAll('=', '')}.s';

/// An expired token is renewed before the request, not after a 401.
void main() {
  final now = DateTime.utc(2026, 11, 27, 12);
  int at(Duration d) => now.add(d).millisecondsSinceEpoch ~/ 1000;

  test('expired or within 30 s: renew first', () {
    expect(
      AuthInterceptor.expiresSoon(
        _jwt(at(-const Duration(minutes: 5))),
        now: now,
      ),
      isTrue,
    );
    expect(
      AuthInterceptor.expiresSoon(
        _jwt(at(const Duration(seconds: 10))),
        now: now,
      ),
      isTrue,
    );
  });

  test('still valid, or not a JWT: as is', () {
    expect(
      AuthInterceptor.expiresSoon(
        _jwt(at(const Duration(minutes: 10))),
        now: now,
      ),
      isFalse,
    );
    expect(AuthInterceptor.expiresSoon('opaque-token', now: now), isFalse);
  });
}

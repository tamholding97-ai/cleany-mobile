import 'dart:math';

import '../network/network_exception.dart';

final _random = Random();

/// A realistic wait, as the prototype's server (`lat()`).
Future<void> sampleDelay([int minMs = 260, int maxMs = 640]) =>
    Future<void>.delayed(
      Duration(milliseconds: minMs + _random.nextInt(maxMs - minMs)),
    );

/// A prototype `fail(code)`: its message is the string key, worded in the
/// member's language when shown (`localizedAppMessage`).
AppException sampleError(String code, [Map<String, Object> params = const {}]) {
  final query = params.isEmpty
      ? ''
      : '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
  return BadRequestException('t:err_$code$query', errorCode: code);
}

/// A prototype `fail('validation', { errors })`.
ValidationException sampleValidation(Map<String, String> errors) =>
    ValidationException(
      't:err_validation',
      errorCode: 'validation',
      fieldErrors: {
        for (final e in errors.entries) e.key: ['t:err_${e.value}'],
      },
    );

/// The sample sign-in's password for whoever is signed in. Lets the account
/// sample change the one sign-in checks, as one server would.
abstract interface class SamplePasswords {
  String get currentPassword;
  set currentPassword(String value);
}

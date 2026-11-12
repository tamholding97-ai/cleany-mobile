import '../constants/app_constants.dart';
import '../extensions/string_extensions.dart';

/// Reusable form-field validators. Returns `null` when valid, otherwise an
/// error message the field can render. Messages are English defaults —
/// pass a localized [message] override wherever the caller has a
/// `BuildContext`/`AppLocalizations` available.
abstract final class Validators {
  static String? required(String? value, {String message = 'Required'}) {
    if (value.isNullOrBlank) return message;
    return null;
  }

  /// Spaces around it don't count (a keyboard's autocomplete adds one
  /// after the address) — every form trims the email before sending it.
  static String? email(String? value, {String message = 'Invalid email'}) {
    if (value.isNullOrBlank) return message;
    if (!value!.trim().isValidEmail) return message;
    return null;
  }

  static String? minLength(
    String? value,
    int min, {
    String Function(int min)? message,
  }) {
    if ((value ?? '').length < min) {
      return message?.call(min) ?? 'Must be at least $min characters';
    }
    return null;
  }

  static String? maxLength(
    String? value,
    int max, {
    String Function(int max)? message,
  }) {
    if ((value ?? '').length > max) {
      return message?.call(max) ?? 'Must be at most $max characters';
    }
    return null;
  }

  /// A person's name as the API accepts it: 2–100 characters, not blank.
  static String? name(String? value, {String message = 'Enter your name'}) {
    final v = (value ?? '').trim();
    return v.length >= AppConstants.minNameLength &&
            v.length <= AppConstants.maxNameLength
        ? null
        : message;
  }

  /// The API's rule (registration, reset, change): 8–72 characters with
  /// an uppercase letter, a lowercase letter, a number and a symbol.
  /// Checked here so a weak password never costs a round trip.
  static String? password(
    String? value, {
    String message =
        'Use 8–72 characters with an uppercase letter, a lowercase letter, '
        'a number and a symbol',
  }) {
    final v = value ?? '';
    final ok =
        v.length >= AppConstants.minPasswordLength &&
        v.length <= AppConstants.maxPasswordLength &&
        RegExp('[A-Z]').hasMatch(v) &&
        RegExp('[a-z]').hasMatch(v) &&
        RegExp('[0-9]').hasMatch(v) &&
        RegExp('[^A-Za-z0-9]').hasMatch(v);
    return ok ? null : message;
  }

  static String? phone(
    String? value, {
    String message = 'Invalid phone number',
  }) {
    if (value.isNullOrBlank) return message;
    final digitsOnly = value!.replaceAll(RegExp(r'[\s\-()]'), '');
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(digitsOnly)) return message;
    return null;
  }

  /// The local part typed into `QatarPhoneField` — always exactly 8
  /// digits (no country code, no leading zero), since the field's own
  /// input formatters already strip anything else.
  static String? qatarMobile(
    String? value, {
    String message = 'Enter an 8-digit mobile number',
  }) {
    if (!RegExp(r'^[0-9]{8}$').hasMatch(value ?? '')) return message;
    return null;
  }

  /// Confirm-password style check — `value` must equal `other()` (read
  /// lazily so it always reflects the current text of the field being
  /// matched against).
  static String? Function(String?) match(
    String? Function() other, {
    String message = 'Passwords do not match',
  }) {
    return (value) => value == other() ? null : message;
  }

  /// Combines validators, returning the first non-null error.
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}

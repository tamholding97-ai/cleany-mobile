import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as gg;
import '../../features/auth/presentation/view/login_page.dart';
import '../../features/splash/controllers/splash_controller.dart';
import '../../main.dart';
import '../service/local_data_manager.dart';
import '../service/webservice/dio_helper.dart';

class GeneralError extends Failure {
  GeneralError(e, [String? text])
      : super(text ?? e?.toString() ?? 'There was an Error, Please try again');
}

class StopFailure extends Failure {
  StopFailure([String? reason])
      : super(reason ?? 'There was an Error, Please try again');
}

class ServerFailure extends Failure {
  ServerFailure(super.message);

  factory ServerFailure.fromDioError(DioException e) {
    logger.e(e.response);
    if (e.response?.statusCode == 401) {
      final hadToken = dataManager.getToken() != null;
      dataManager.removeLoggedUser();
      // Only redirect to Login when the user was actually logged in (session expired).
      // Avoid redirecting when on Register/Verify or any unauthenticated flow.
      if (hadToken && gg.Get.currentRoute != "/$LoginPage") {
        gg.Get.offAll(() => const LoginPage());
      }
    }
    if (e.type == DioExceptionType.connectionError &&
        e.error is SocketException) {
      providerContainer.read(hasInternetProvider2.notifier).state = false;
    }

    return switch (e.type) {
      DioExceptionType.badResponse => ServerFailure.fromResponse(e.response),
      _ => e.response != null
          ? ServerFailure.fromResponse(e.response)
          : ServerFailure(e.message ?? 'Something went wrong'),
    };
  }

  static String getMessage(int? code) {
    switch (code) {
      case 400:
        return 'Bad Request';
      case 401:
        return "No active account found with the given credentials";
      case 403:
        return "You are not authorized to access this endpoint";
      case 404:
        return "The endpoint you are trying to access is not found";
      case 422:
        return "Please check your input and try again.";
      case 406:
        return "Code Expired or not correct";
      case 500:
        return "Something went wrong";
      case 503:
        return "Service is unavailable";
      default:
        return "Something went wrong";
    }
  }

  factory ServerFailure.fromResponse(Response<dynamic>? response) {
    final data = response?.data;
    if (data is String && data.trim().isNotEmpty) {
      return ServerFailure(data.trim());
    }
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final extracted = extractApiErrorMessage(map);
      if (extracted != null && extracted.trim().isNotEmpty) {
        return ServerFailure(extracted.trim());
      }
    }
    return ServerFailure(getMessage(response?.statusCode));
  }
}

/// True for umbrella texts when the real detail lives under [errors] / [error].
bool _isGenericValidationUmbrellaMessage(String s) {
  final t = s.toLowerCase().trim();
  const generic = <String>{
    'validation errors',
    'the given data was invalid.',
    'the given data was invalid',
    'unprocessable entity',
  };
  return generic.contains(t);
}

/// Collects messages from `{ "field": ["msg"] }` or `{ "field": "msg" }`.
List<String> _collectFieldErrorStrings(dynamic raw) {
  final out = <String>[];
  if (raw is Map) {
    for (final v in raw.values) {
      if (v is List) {
        for (final e in v) {
          final t = e?.toString().trim();
          if (t != null && t.isNotEmpty) out.add(t);
        }
      } else if (v != null) {
        final t = v.toString().trim();
        if (t.isNotEmpty) out.add(t);
      }
    }
  } else if (raw is List) {
    for (final e in raw) {
      final t = e?.toString().trim();
      if (t != null && t.isNotEmpty) out.add(t);
    }
  }
  return out;
}

/// Pulls a user-facing string from API JSON: field maps under `errors` / `error`
/// take priority over generic `message` (e.g. "Validation errors").
String? extractApiErrorMessage(Map<String, dynamic> map) {
  final fieldParts = <String>[];
  fieldParts.addAll(_collectFieldErrorStrings(map['errors']));

  final err = map['error'];
  if (err is Map) {
    fieldParts.addAll(_collectFieldErrorStrings(err));
  } else if (err is String && err.trim().isNotEmpty) {
    fieldParts.add(err.trim());
  } else if (err is List) {
    fieldParts.addAll(_collectFieldErrorStrings(err));
  }

  if (fieldParts.isNotEmpty) {
    return fieldParts.join('\n');
  }

  dynamic msg = map['message'] ?? map['msg'];
  if (msg != null) {
    final s = _stringifyMessageValue(msg);
    if (s != null && s.isNotEmpty) {
      if (!_isGenericValidationUmbrellaMessage(s)) return s;
    }
  }

  final nested = map['data'];
  if (nested is Map<String, dynamic>) {
    return extractApiErrorMessage(Map<String, dynamic>.from(nested));
  }

  return null;
}

String? _stringifyMessageValue(dynamic v) {
  if (v == null) return null;
  if (v is String) return v.trim().isEmpty ? null : v.trim();
  if (v is List) {
    final parts = v.map((e) => e.toString().trim()).where((s) => s.isNotEmpty);
    if (parts.isEmpty) return null;
    return parts.join('\n');
  }
  return v.toString().trim().isEmpty ? null : v.toString().trim();
}

abstract class Failure {
  final String message;

  Failure(this.message);

  @override
  String toString() {
    return message;
  }
}

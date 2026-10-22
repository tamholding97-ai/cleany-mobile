import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/ui/shared_widgets/auth_required_prompt.dart';
import 'package:flutter/material.dart';

/// Blocks actions that need a signed-in user (no bearer token).
abstract class GuestModeGuard {
  GuestModeGuard._();

  static bool get requiresSignIn {
    final t = dataManager.getToken()?.toString().trim();
    return t == null || t.isEmpty;
  }

  /// Shows Login / Register bottom sheet when a token is required.
  static void promptSignIn(
    BuildContext context, {
    String? title,
    String? message,
  }) {
    showAuthRequiredPrompt(
      context,
      title: title,
      message: message,
    );
  }

  /// Returns `true` if the action must **not** run (shows auth bottom sheet).
  static bool blockIfNeedsSignIn(
    BuildContext context, {
    String? message,
    String? title,
  }) {
    if (!requiresSignIn) return false;
    promptSignIn(context, title: title, message: message);
    return true;
  }
}

import 'package:flutter/services.dart';

/// The app's touch feedback, in one place (standard iOS / Android
/// practice — feedback that matches the action, not a buzz on every
/// tap). Nothing on the web.
abstract final class Haptics {
  /// A button, card or tile pressed; saving with the heart.
  static void tap() => HapticFeedback.lightImpact();

  /// Choosing between options: a tab, a segment, a toggle, a slide.
  static void select() => HapticFeedback.selectionClick();

  /// Something important went through (an offer redeemed).
  static void success() => HapticFeedback.mediumImpact();
}

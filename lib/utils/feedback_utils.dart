import 'package:flutter/services.dart';

/// Centralized haptic feedback for a consistent tactile experience.
class FeedbackUtils {
  /// Light tap — for button presses, option selection
  static void lightTap() {
    HapticFeedback.lightImpact();
  }

  /// Medium tap — for completing a lesson step
  static void mediumTap() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy tap — for completing a lesson or test
  static void heavyTap() {
    HapticFeedback.heavyImpact();
  }

  /// Selection click — for toggling options
  static void selectionClick() {
    HapticFeedback.selectionClick();
  }

  /// Success vibration pattern — correct answer
  static void success() {
    HapticFeedback.mediumImpact();
  }

  /// Error vibration — wrong answer
  static void error() {
    HapticFeedback.heavyImpact();
  }

  /// Celebration — passing a test
  static Future<void> celebration() async {
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 150));
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 150));
    HapticFeedback.lightImpact();
  }
}

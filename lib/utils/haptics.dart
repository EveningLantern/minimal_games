import 'package:flutter/services.dart';

/// Lightweight haptic wrappers so callers don't import flutter/services directly.
abstract final class AppHaptics {
  static Future<void> light() => HapticFeedback.lightImpact();
  static Future<void> medium() => HapticFeedback.mediumImpact();
  static Future<void> heavy() => HapticFeedback.heavyImpact();
  static Future<void> select() => HapticFeedback.selectionClick();
}

import 'package:flutter/services.dart';

class HapticService {
  static Future<void> onSingleTasbih() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> onMilestoneReached() async {
    try {
      await SystemSound.play(SystemSoundType.alert);
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }
  static Future<void> onQiblaAligned() async {
    try { await HapticFeedback.lightImpact(); } catch (_) {}
  }
}

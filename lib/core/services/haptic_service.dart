import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

class HapticService {
  static Future<void> onSingleTasbih() async {
    if (kIsWeb) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(duration: 28, amplitude: 80);
    } else {
      await HapticFeedback.lightImpact();
    }
  }

  /// Custom vibration pattern when reaching target (e.g., 33 or 100).
  static Future<void> onMilestoneReached() async {
    if (kIsWeb) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    final hasCustom = await Vibration.hasCustomVibrationsSupport() ?? false;

    if (hasVibrator && hasCustom) {
      await Vibration.vibrate(
        pattern: [0, 120, 80, 160, 80, 260],
        intensities: [0, 160, 0, 210, 0, 255],
      );
    } else if (hasVibrator) {
      await Vibration.vibrate(duration: 300);
    } else {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      await HapticFeedback.heavyImpact();
    }
  }

  static Future<void> onQiblaAligned() async {
    if (kIsWeb) return;
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (hasVibrator) {
      await Vibration.vibrate(duration: 60, amplitude: 140);
    } else {
      await HapticFeedback.mediumImpact();
    }
  }
}

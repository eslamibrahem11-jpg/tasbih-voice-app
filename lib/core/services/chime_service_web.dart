import 'dart:js_interop';

@JS('unlockTasbihAudio')
external void _unlockTasbihAudio();

@JS('playTasbihChime')
external void _playTasbihChime();

void unlockAudio() {
  try {
    _unlockTasbihAudio();
  } catch (_) {}
}

void playMilestoneChime() {
  try {
    _playTasbihChime();
  } catch (_) {}
}

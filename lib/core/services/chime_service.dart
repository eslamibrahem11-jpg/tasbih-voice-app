import 'chime_service_stub.dart'
    if (dart.library.js_interop) 'chime_service_web.dart' as impl;

class ChimeService {
  static void unlock() => impl.unlockAudio();
  static void playMilestone() => impl.playMilestoneChime();
}

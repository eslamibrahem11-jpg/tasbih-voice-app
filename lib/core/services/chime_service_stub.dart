import 'package:audioplayers/audioplayers.dart';

final AudioPlayer _player = AudioPlayer();
bool _configured = false;

Future<void> _ensureConfigured() async {
  if (_configured) return;
  _configured = true;
  try {
    await _player.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {
            AVAudioSessionOptions.defaultToSpeaker,
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.notification,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setVolume(1.0);
  } catch (_) {}
}

void unlockAudio() {
  _ensureConfigured();
}

void playMilestoneChime() {
  () async {
    try {
      await _ensureConfigured();
      await _player.stop();
      await _player.setVolume(1.0);
      await _player.play(AssetSource('audio/chime_33.wav'));
    } catch (_) {}
  }();
}

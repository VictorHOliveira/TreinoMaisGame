import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._();
  SoundService._() {
    _player.onPlayerComplete.listen((_) {});
  }
  factory SoundService() => _instance;

  final AudioPlayer _player = AudioPlayer();
  String _currentSoundId = 'beep_digital';

  static const Map<String, String> sounds = {
    'beep_digital': 'Digital Beep',
    'bell_ding': 'Bell Ding',
    'pop_click': 'Pop Click',
    'soft_chime': 'Soft Chime',
    'notification_gentle': 'Gentle',
  };

  void setSound(String soundId) {
    _currentSoundId = soundId;
  }

  String get currentSoundId => _currentSoundId;

  Future<void> playRestComplete() async {
    await _play(_currentSoundId);
  }

  Future<void> playPreview(String soundId) async {
    await _play(soundId);
  }

  Future<void> _play(String soundId) async {
    try {
      await _player.stop();
      await _player.setSource(AssetSource('sounds/$soundId.wav'));
      await _player.resume();
    } catch (e) {
      debugPrint('SoundService._play error for $soundId: $e');
      HapticFeedback.lightImpact();
    }
  }
}

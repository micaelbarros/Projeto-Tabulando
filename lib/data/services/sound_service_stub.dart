import 'package:flutter/services.dart';

import 'sound_service.dart';

class _NativeSoundService implements SoundService {
  @override
  void playCorrect({int combo = 1}) {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
  }

  @override
  void playWrong() {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
  }

  @override
  void playTimeout() {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.vibrate();
  }

  @override
  void playVictory() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.heavyImpact();
  }
}

SoundService createPlatformSoundService() => _NativeSoundService();

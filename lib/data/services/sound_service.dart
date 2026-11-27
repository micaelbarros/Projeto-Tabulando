import 'sound_service_stub.dart'
    if (dart.library.js_interop) 'sound_service_web.dart';

/// Cross-platform audio feedback interface for the Tabulando race quiz.
abstract class SoundService {
  void playCorrect({int combo = 1});
  void playWrong();
  void playTimeout();
  void playVictory();
}

/// No-op sound implementation for deterministic tests.
class SilentSoundService implements SoundService {
  const SilentSoundService();

  @override
  void playCorrect({int combo = 1}) {}

  @override
  void playWrong() {}

  @override
  void playTimeout() {}

  @override
  void playVictory() {}
}

/// Returns the platform-appropriate [SoundService] (Web Audio API on Web,
/// system feedback on Android/Desktop).
SoundService createDefaultSoundService() => createPlatformSoundService();

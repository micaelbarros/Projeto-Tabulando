import 'dart:js_interop';

import 'sound_service.dart';

@JS('tabulandoAudio')
external _TabulandoAudioJs? get _tabulandoAudio;

extension type _TabulandoAudioJs(JSObject _) implements JSObject {
  external void playCorrect(int combo);
  external void playWrong();
  external void playTimeout();
  external void playVictory();
}

class _WebSoundService implements SoundService {
  @override
  void playCorrect({int combo = 1}) {
    try {
      _tabulandoAudio?.playCorrect(combo);
    } catch (_) {}
  }

  @override
  void playWrong() {
    try {
      _tabulandoAudio?.playWrong();
    } catch (_) {}
  }

  @override
  void playTimeout() {
    try {
      _tabulandoAudio?.playTimeout();
    } catch (_) {}
  }

  @override
  void playVictory() {
    try {
      _tabulandoAudio?.playVictory();
    } catch (_) {}
  }
}

SoundService createPlatformSoundService() => _WebSoundService();

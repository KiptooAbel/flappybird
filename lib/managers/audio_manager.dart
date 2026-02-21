import 'package:flame_audio/flame_audio.dart';

/// Centralised audio management using flame_audio.
///
/// flame_audio caches AudioPlayers so repeated calls don't recreate objects,
/// giving lower latency and better performance than raw audioplayers.
class AudioManager {
  bool _initialized = false;
  bool _isMusicPlaying = false;

  // Volume levels
  static const double _sfxVolume = 0.85;
  static const double _musicVolume = 0.28;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Flutter's rootBundle requires the full 'assets/' prefix.
    // flame_audio/audioplayers default is 'audio/', override to 'assets/'.
    FlameAudio.audioCache.prefix = 'assets/';

    // Pre-cache all sound assets for instant playback
    await FlameAudio.audioCache.loadAll([
      'sounds/flap.wav',
      'sounds/point.wav',
      'sounds/hit.wav',
      'sounds/die.wav',
      'sounds/background.mp3',
    ]);
  }

  // ── SFX ─────────────────────────────────────────────────────────────────────

  Future<void> playFlap() async {
    if (!_initialized) return;
    try {
      await FlameAudio.play('sounds/flap.wav', volume: _sfxVolume);
    } catch (_) {}
  }

  Future<void> playPoint() async {
    if (!_initialized) return;
    try {
      await FlameAudio.play('sounds/point.wav', volume: _sfxVolume);
    } catch (_) {}
  }

  Future<void> playHit() async {
    if (!_initialized) return;
    try {
      await FlameAudio.play('sounds/hit.wav', volume: _sfxVolume);
    } catch (_) {}
  }

  Future<void> playDie() async {
    if (!_initialized) return;
    try {
      await FlameAudio.play('sounds/die.wav', volume: _sfxVolume * 0.9);
    } catch (_) {}
  }

  /// Level-up fanfare: play point twice in quick succession with a short delay.
  Future<void> playLevelUp() async {
    if (!_initialized) return;
    try {
      await FlameAudio.play('sounds/point.wav', volume: 1.0);
      await Future.delayed(const Duration(milliseconds: 180));
      await FlameAudio.play('sounds/point.wav', volume: 1.0);
      await Future.delayed(const Duration(milliseconds: 180));
      await FlameAudio.play('sounds/point.wav', volume: 1.0);
    } catch (_) {}
  }

  // ── Background music ─────────────────────────────────────────────────────────

  Future<void> playBackgroundMusic() async {
    if (!_initialized || _isMusicPlaying) return;
    try {
      await FlameAudio.bgm.play('sounds/background.mp3', volume: _musicVolume);
      _isMusicPlaying = true;
    } catch (_) {}
  }

  Future<void> stopBackgroundMusic() async {
    if (!_isMusicPlaying) return;
    try {
      await FlameAudio.bgm.stop();
      _isMusicPlaying = false;
    } catch (_) {}
  }

  void dispose() {
    FlameAudio.bgm.dispose();
  }
}

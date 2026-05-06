import 'package:audioplayers/audioplayers.dart';

/// A Dart-only AudioPool wrapper using the audioplayers package.
abstract final class AudioPool {
  // audioplayers automatically looks in the 'assets/' folder,
  // so we specify the relative paths inside 'assets/'.
  static const paddleHit = 'sounds/paddle_hit.wav';
  static const brickBreak = 'sounds/brick_break.wav';
  static const wallBounce = 'sounds/wall_bounce.wav';
  static const powerupCatch = 'sounds/powerup_catch.wav';
  static const lifeLost = 'sounds/life_lost.wav';
  static const levelClear = 'sounds/level_clear.wav';

  static final List<String> _allSounds = [
    paddleHit,
    brickBreak,
    wallBounce,
    powerupCatch,
    lifeLost,
    levelClear,
  ];

  static final List<AudioPlayer> _players = [];
  static int _currentPlayer = 0;

  static Future<void> init() async {
    // Android-only low-latency audio context (safe to call on all platforms)
    try {
      await AudioPlayer.global.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          usageType: AndroidUsageType.game,
          contentType: AndroidContentType.sonification,
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
    } catch (_) {}

    // Create a pool of 6 players to allow overlapping sounds
    for (int i = 0; i < 6; i++) {
      _players.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    }

    // Pre-cache all sounds into memory
    try {
      for (final sound in _allSounds) {
        await AudioCache.instance.load(sound);
      }
    } catch (_) {}
  }

  static Future<void> play(String asset) async {
    if (_players.isEmpty) return;

    try {
      final player = _players[_currentPlayer];
      _currentPlayer = (_currentPlayer + 1) % _players.length;
      await player.play(AssetSource(asset), mode: PlayerMode.lowLatency);
    } catch (_) {}
  }
}

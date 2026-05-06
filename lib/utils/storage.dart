import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent storage wrapper using SharedPreferences.
/// Handles: high score, score history, sound, haptics, ball speed.
abstract final class AppStorage {
  static const _keyHighScore    = 'high_score';
  static const _keyScores       = 'scores';        // JSON list "score|timestamp"
  static const _keySound        = 'sound_enabled';
  static const _keyHaptics      = 'haptics_enabled';
  static const _keyBallSpeed    = 'ball_speed';    // 'slow'|'normal'|'fast'

  // ── High score ──────────────────────────
  static Future<int> getHighScore() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_keyHighScore) ?? 0;
  }

  static Future<void> saveHighScore(int score) async {
    final p = await SharedPreferences.getInstance();
    final current = p.getInt(_keyHighScore) ?? 0;
    if (score > current) await p.setInt(_keyHighScore, score);
  }

  // ── Score history (top 10) ───────────────
  static Future<List<ScoreEntry>> getScores() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_keyScores) ?? [];
    return raw.map(ScoreEntry.fromString).whereType<ScoreEntry>().toList();
  }

  static Future<void> addScore(int score) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList(_keyScores) ?? [];
    final entries = raw
        .map(ScoreEntry.fromString)
        .whereType<ScoreEntry>()
        .toList();

    entries.add(ScoreEntry(
      score: score,
      date: DateTime.now(),
    ));

    // Keep top 10 by score
    entries.sort((a, b) => b.score.compareTo(a.score));
    final top10 = entries.take(10).map((e) => e.toString()).toList();
    await p.setStringList(_keyScores, top10);

    // Also update high score
    await saveHighScore(score);
  }

  // ── Settings ─────────────────────────────

  static final ValueNotifier<bool> soundEnabled = ValueNotifier(true);
  static final ValueNotifier<bool> hapticsEnabled = ValueNotifier(true);
  static final ValueNotifier<String> ballSpeed = ValueNotifier('normal');

  static Future<void> initSettings() async {
    final p = await SharedPreferences.getInstance();
    soundEnabled.value = p.getBool(_keySound) ?? true;
    hapticsEnabled.value = p.getBool(_keyHaptics) ?? true;
    ballSpeed.value = p.getString(_keyBallSpeed) ?? 'normal';
  }

  static Future<bool> getSoundEnabled() async => soundEnabled.value;
  static Future<void> setSoundEnabled(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_keySound, v);
    soundEnabled.value = v;
  }

  static Future<bool> getHapticsEnabled() async => hapticsEnabled.value;
  static Future<void> setHapticsEnabled(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_keyHaptics, v);
    hapticsEnabled.value = v;
  }

  static Future<String> getBallSpeed() async => ballSpeed.value;
  static Future<void> setBallSpeed(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_keyBallSpeed, v);
    ballSpeed.value = v;
  }
}

// ── Score entry model ────────────────────
class ScoreEntry {
  const ScoreEntry({required this.score, required this.date});

  final int score;
  final DateTime date;

  static ScoreEntry? fromString(String raw) {
    try {
      final parts = raw.split('|');
      return ScoreEntry(
        score: int.parse(parts[0]),
        date: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[1])),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() => '$score|${date.millisecondsSinceEpoch}';
}

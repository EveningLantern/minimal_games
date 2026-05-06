import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'ball.dart';
import 'brick.dart';
import 'paddle.dart';
import 'particle.dart';
import 'level_data.dart';
import 'falling_powerup.dart';
import '../theme/app_colors.dart';
import '../utils/storage.dart';
import '../utils/audio_pool.dart';

// ─────────────────────────────────────────
// Enums
// ─────────────────────────────────────────

enum GameState { idle, launching, playing, paused, levelComplete, gameOver }

enum BallSpeedPreset { slow, normal, fast }

// ─────────────────────────────────────────
// GameEngine
// ─────────────────────────────────────────

class GameEngine {
  GameEngine({
    required TickerProvider vsync,
    required this.screenWidth,
    required this.screenHeight,
    required this.onStateChanged,
    required this.onGameOver,
    this.speedPreset = BallSpeedPreset.normal,
  }) {
    _ticker = vsync.createTicker(_onTick);
  }

  final double screenWidth;
  final double screenHeight;
  final VoidCallback onStateChanged;
  final Function(int score) onGameOver;
  BallSpeedPreset speedPreset;

  late final Ticker _ticker;
  Duration? _lastTime;

  /// Fires every frame while playing — CustomPainter listens to this
  /// instead of needing setState(), keeping the game loop off the
  /// widget rebuild path entirely.
  final ChangeNotifier repaintNotifier = ChangeNotifier();

  // ── Public state ──
  GameState _state = GameState.idle;
  GameState get state => _state;

  int _score = 0;
  int get score => _score;

  int _lives = 3;
  int get lives => _lives;

  int _currentLevel = 1;
  int get currentLevel => _currentLevel;

  int _highScore = 0;
  int get highScore => _highScore;

  void setHighScore(int v) => _highScore = v;

  // ── Game objects ──
  late Paddle _paddle;
  Paddle get paddle => _paddle;

  final List<Ball> _balls = [];
  List<Ball> get balls => List.unmodifiable(_balls);

  final List<Brick> _bricks = [];
  List<Brick> get bricks => List.unmodifiable(_bricks);

  final List<Particle> _particles = [];
  List<Particle> get particles => List.unmodifiable(_particles);

  final List<FallingPowerUp> _fallingPowerUps = [];
  List<FallingPowerUp> get fallingPowerUps => List.unmodifiable(_fallingPowerUps);

  final Map<FallingPowerUpType, double> _activePUTimers = {};
  Map<FallingPowerUpType, double> get activePowerUpTimers =>
      Map.unmodifiable(_activePUTimers);

  double _activeBallRadius = 10.0;
  static const double _normalBallRadius = 10.0;
  static const double _bigBallRadius    = 16.0;

  // ── Speed tracking ──
  int _bricksDestroyed = 0;
  double _currentSpeed = 320.0;

  double get _baseSpeed {
    switch (speedPreset) {
      case BallSpeedPreset.slow:   return 240.0;
      case BallSpeedPreset.normal: return 320.0;
      case BallSpeedPreset.fast:   return 430.0;
    }
  }

  static const double _speedStep = 1.05; // +5% per 5 bricks

  // ─────────────────────────────────────────
  // Helpers for Sound/Haptics
  // ─────────────────────────────────────────

  bool get _playHaptics => AppStorage.hapticsEnabled.value;
  bool get _playSound => AppStorage.soundEnabled.value;

  void _hapticWall() {
    if (_playHaptics) HapticFeedback.lightImpact();
    if (_playSound) AudioPool.play(AudioPool.wallBounce);
  }

  void _hapticPaddle() {
    if (_playHaptics) HapticFeedback.mediumImpact();
    if (_playSound) AudioPool.play(AudioPool.paddleHit);
  }

  void _hapticBrick() {
    if (_playHaptics) HapticFeedback.heavyImpact();
    if (_playSound) AudioPool.play(AudioPool.brickBreak);
  }

  void _hapticPowerUp() {
    if (_playSound) AudioPool.play(AudioPool.powerupCatch);
    if (_playHaptics) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 80), () {
        HapticFeedback.heavyImpact();
      });
    }
  }

  // ─────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────

  void startGame() {
    _score = 0;
    _lives = 3;
    _currentLevel = 1;
    _bricksDestroyed = 0;
    _currentSpeed = _baseSpeed;
    _balls.clear();
    _particles.clear();
    _fallingPowerUps.clear();
    _activePUTimers.clear();
    _activeBallRadius = _normalBallRadius;
    _initPaddle();
    _loadLevel(_currentLevel);
    _spawnRestingBall();
    _setState(GameState.launching);
    _startTicker();
    onStateChanged();
  }

  void launchBall() {
    if (_state != GameState.launching || _balls.isEmpty) return;
    final rng = math.Random();
    final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * (math.pi / 3);
    _balls[0].velocity = Offset(
      math.cos(angle) * _currentSpeed,
      math.sin(angle) * _currentSpeed,
    );
    _setState(GameState.playing);
    onStateChanged();
  }

  void nextLevel() {
    if (_currentLevel >= Levels.totalLevels) {
      onGameOver(_score);
      _setState(GameState.gameOver);
      onStateChanged();
      return;
    }
    _currentLevel++;
    _currentSpeed = _baseSpeed;
    _balls.clear();
    _particles.clear();
    _fallingPowerUps.clear();
    _activePUTimers.clear();
    _activeBallRadius = _normalBallRadius;
    _initPaddle();
    _loadLevel(_currentLevel);
    _spawnRestingBall();
    _setState(GameState.launching);
    _startTicker();
    onStateChanged();
  }

  void retryGame() => startGame();

  void pause() {
    if (_state != GameState.playing && _state != GameState.launching) return;
    _stopTicker();
    _setState(GameState.paused);
    onStateChanged();
  }

  void resume() {
    if (_state != GameState.paused) return;
    _setState(GameState.playing);
    _startTicker();
    onStateChanged();
  }

  void handleDragUpdate(double deltaX) {
    _paddle.move(deltaX);
    if (_state == GameState.launching && _balls.isNotEmpty) {
      _balls[0].position = _paddle.ballRestPosition(_activeBallRadius);
    }
    // No onStateChanged here — the canvas repaints via the Ticker.
    // Calling onStateChanged/setState on every drag event causes jank.
  }

  void dispose() {
    _ticker.dispose();
    repaintNotifier.dispose();
  }

  // ─────────────────────────────────────────
  // Ticker
  // ─────────────────────────────────────────

  void _onTick(Duration elapsed) {
    if (_state == GameState.playing) {
      final double dt = _lastTime == null
          ? 0
          : ((elapsed - _lastTime!).inMicroseconds / 1e6).clamp(0.0, 0.032);
      _update(dt);
    }
    _lastTime = elapsed;
    // Only notify the painter when the game is active.
    // Avoids listener accumulation when paused/game-over.
    if (_state == GameState.playing || _state == GameState.launching) {
      // ignore: invalid_use_of_protected_member,invalid_use_of_visible_for_testing_member
      repaintNotifier.notifyListeners();
    }
  }

  // ─────────────────────────────────────────
  // Update
  // ─────────────────────────────────────────

  void _update(double dt) {
    _paddle.update(dt);

    // Move all balls and handle wall/paddle collisions.
    // Safe to iterate _balls directly here — no balls are added/removed
    // during this pass (only deactivated via isActive = false).
    for (int i = 0; i < _balls.length; i++) {
      final ball = _balls[i];
      if (!ball.isActive) continue;
      ball.update(dt);
      _wallCollision(ball);
      _paddleCollision(ball);
    }

    // Brick collisions (separate pass — ball count stable here too).
    for (int i = 0; i < _balls.length; i++) {
      final ball = _balls[i];
      if (!ball.isActive) continue;
      _brickCollisions(ball);
    }

    // Flash timers
    for (final brick in _bricks) {
      if (!brick.isDestroyed) brick.updateFlash(dt);
    }

    // Remove lost balls
    _balls.removeWhere((ball) {
      if (!ball.isActive) return true;
      if (ball.position.dy > screenHeight + ball.radius) {
        ball.isActive = false;
        return true;
      }
      return false;
    });

    // No balls left → lose a life
    if (_balls.isEmpty) _loseLife();

    // Falling power-ups
    _updateFallingPowerUps(dt);

    // Particles
    for (final p in _particles) p.update(dt);
    _particles.removeWhere((p) => p.isDead);

    // Level complete?
    if (_state == GameState.playing &&
        _bricks.every((b) => b.isDestroyed)) {
      if (_playSound) AudioPool.play(AudioPool.levelClear);
      _setState(GameState.levelComplete);
      _stopTicker();
      onStateChanged();
    }
  }

  // ─────────────────────────────────────────
  // Collision: walls
  // ─────────────────────────────────────────

  void _wallCollision(Ball ball) {
    if (ball.position.dx - ball.radius <= 0) {
      ball.position = Offset(ball.radius, ball.position.dy);
      ball.reflectX();
      _hapticWall();
    } else if (ball.position.dx + ball.radius >= screenWidth) {
      ball.position = Offset(screenWidth - ball.radius, ball.position.dy);
      ball.reflectX();
      _hapticWall();
    }
    if (ball.position.dy - ball.radius <= 0) {
      ball.position = Offset(ball.position.dx, ball.radius);
      ball.reflectY();
      _hapticWall();
    }
  }

  // ─────────────────────────────────────────
  // Collision: paddle
  // ─────────────────────────────────────────

  void _paddleCollision(Ball ball) {
    if (ball.velocity.dy <= 0) return;
    if (!ball.overlapsRect(_paddle.rect)) return;

    // Push above paddle
    ball.position = Offset(
      ball.position.dx,
      _paddle.rect.top - ball.radius - 0.5,
    );

    // Angle from hit position: centre=straight up, edge=±65°
    final rel = ((ball.position.dx - _paddle.centerX) / (_paddle.width / 2))
        .clamp(-1.0, 1.0);
    const maxA = 65.0 * math.pi / 180.0;
    final angle = rel * maxA - math.pi / 2;

    ball.velocity = Offset(
      math.cos(angle) * _currentSpeed,
      math.sin(angle) * _currentSpeed,
    );
    ball.clampAngle();
    _hapticPaddle();
  }

  // ─────────────────────────────────────────
  // Collision: bricks
  // ─────────────────────────────────────────

  void _brickCollisions(Ball ball) {
    for (final brick in _bricks) {
      if (brick.isDestroyed) continue;
      if (!ball.overlapsRect(brick.rect)) continue;

      final bx = ball.position.dx;
      final by = ball.position.dy;
      final r = ball.radius;
      final br = brick.rect;

      // Penetration on each axis
      final oLeft  = (bx + r) - br.left;
      final oRight = br.right - (bx - r);
      final oTop   = (by + r) - br.top;
      final oBot   = br.bottom - (by - r);
      final minH = math.min(oLeft, oRight);
      final minV = math.min(oTop, oBot);

      if (minH < minV) {
        ball.reflectX();
        ball.position = oLeft < oRight
            ? Offset(br.left - r - 0.5, by)
            : Offset(br.right + r + 0.5, by);
      } else {
        ball.reflectY();
        ball.position = oTop < oBot
            ? Offset(bx, br.top - r - 0.5)
            : Offset(bx, br.bottom + r + 0.5);
      }

      brick.triggerFlash();
      brick.hp--;
      _hapticBrick();
      if (brick.isDestroyed) _onBrickDestroyed(brick);

      break; // one brick per ball per frame
    }
  }

  void _onBrickDestroyed(Brick brick) {
    _score += brick.scoreValue;
    if (_score > _highScore) _highScore = _score;
    _bricksDestroyed++;

    _particles.addAll(ParticleEmitter.brickBurst(
      origin: brick.rect.center,
      baseColor: brick.color,
    ));

    _particles.add(ParticleEmitter.floatingScore(
      origin: brick.rect.center,
      score: brick.scoreValue,
      color: brick.color,
    ));

    // 15% chance to spawn a falling power-up
    if (math.Random().nextDouble() < 0.15) _spawnFallingPowerUp(brick.rect.center);

    // Speed ramp every 5 bricks — hard cap at 2× base speed
    if (_bricksDestroyed % 5 == 0) {
      final maxSpeed = _baseSpeed * 2.0;
      _currentSpeed = (_currentSpeed * _speedStep).clamp(_baseSpeed, maxSpeed);
      for (final b in _balls) {
        final clamped = (b.speed * _speedStep).clamp(_baseSpeed, maxSpeed);
        b.setSpeed(clamped);
      }
    }

    _applyPowerUp(brick);
  }

  void _applyPowerUp(Brick brick) {
    switch (brick.powerUp) {
      case PowerUpType.none:
        break;
      case PowerUpType.extraLife:
        _lives++;
        _particles.add(ParticleEmitter.floatingIcon(
          origin: brick.rect.center,
          color: AppColors.accentPink,
        ));
      case PowerUpType.widePaddle:
        _paddle.activateWide();
        _particles.add(ParticleEmitter.floatingIcon(
          origin: brick.rect.center,
          color: AppColors.accentBlue,
        ));
      case PowerUpType.multiBall:
        _spawnExtraBall();
        _particles.add(ParticleEmitter.floatingIcon(
          origin: brick.rect.center,
          color: AppColors.accentSand,
        ));
    }
  }

  // ─────────────────────────────────────────
  // Life management
  // ─────────────────────────────────────────

  void _loseLife() {
    if (_state != GameState.playing) return;
    if (_playHaptics) HapticFeedback.vibrate();
    if (_playSound) AudioPool.play(AudioPool.lifeLost);
    _lives--;
    _balls.clear();
    if (_lives <= 0) {
      onGameOver(_score);
      _setState(GameState.gameOver);
      _stopTicker();
      onStateChanged();
    } else {
      _initPaddle();
      _spawnRestingBall();
      _setState(GameState.launching);
      onStateChanged();
    }
  }

  // ─────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────

  void _initPaddle() {
    _paddle = Paddle(screenWidth: screenWidth, screenHeight: screenHeight);
  }

  void _loadLevel(int level) {
    _bricks.clear();
    _bricks.addAll(BrickBuilder.build(
      level: Levels.get(level),
      canvasWidth: screenWidth,
      canvasHeight: screenHeight,
      topOffset: 140.0, // enough room below the HUD + status bar
    ));
  }

  void _spawnRestingBall() {
    _balls.add(Ball(
      position: _paddle.ballRestPosition(_activeBallRadius),
      velocity: Offset.zero,
      radius: _activeBallRadius,
    ));
  }

  // ─────────────────────────────────────────
  // Falling power-up logic
  // ─────────────────────────────────────────

  void _spawnFallingPowerUp(Offset origin) {
    final types = FallingPowerUpType.values;
    final type  = types[math.Random().nextInt(types.length)];
    _fallingPowerUps.add(FallingPowerUp(type: type, origin: origin));
  }

  void _updateFallingPowerUps(double dt) {
    for (final fpu in List<FallingPowerUp>.from(_fallingPowerUps)) {
      fpu.update(dt);
      if (!fpu.collected && fpu.overlapsRect(_paddle.rect)) {
        fpu.collected = true;
        _applyFallingPowerUp(fpu.type);
      }
    }
    _fallingPowerUps.removeWhere(
        (fpu) => fpu.collected || fpu.position.dy > screenHeight + 20);

    // Tick active timers
    final expired = <FallingPowerUpType>[];
    _activePUTimers.updateAll((k, v) => v - dt);
    _activePUTimers.forEach((k, v) { if (v <= 0) expired.add(k); });
    for (final t in expired) {
      _activePUTimers.remove(t);
      _onPowerUpExpired(t);
    }
  }

  void _applyFallingPowerUp(FallingPowerUpType type) {
    _activePUTimers[type] = FallingPowerUp.durations[type]!;
    _hapticPowerUp();
    switch (type) {
      case FallingPowerUpType.threeBall:
        _spawnExtraBall();
        if (_balls.length < 8) _spawnExtraBall();
      case FallingPowerUpType.widePaddle:
        _paddle.activateWide(multiplier: 1.8);
      case FallingPowerUpType.bigBall:
        _activeBallRadius = _bigBallRadius;
        for (final b in _balls) b.radius = _bigBallRadius;
    }
  }

  void _onPowerUpExpired(FallingPowerUpType type) {
    switch (type) {
      case FallingPowerUpType.threeBall:
        break; // balls persist until lost
      case FallingPowerUpType.widePaddle:
        _paddle.deactivateWide();
      case FallingPowerUpType.bigBall:
        _activeBallRadius = _normalBallRadius;
        for (final b in _balls) b.radius = _normalBallRadius;
    }
  }

  void _spawnExtraBall() {
    if (_balls.isEmpty) return;
    final ref = _balls.first;
    final rng = math.Random();
    final baseAngle = math.atan2(ref.velocity.dy, ref.velocity.dx);
    final angle = baseAngle + (rng.nextDouble() - 0.5) * math.pi / 3;
    _balls.add(Ball(
      position: ref.position + const Offset(3, 0),
      velocity: Offset(
        math.cos(angle) * _currentSpeed,
        math.sin(angle) * _currentSpeed,
      ),
    ));
  }

  void _setState(GameState s) => _state = s;

  void _startTicker() {
    _lastTime = null;
    if (!_ticker.isActive) _ticker.start();
  }

  void _stopTicker() {
    if (_ticker.isActive) _ticker.stop();
  }

  // ─────────────────────────────────────────
  // Draw — called by GamePainter.paint()
  // ─────────────────────────────────────────

  void draw(Canvas canvas, Size size) {
    for (final brick in _bricks) {
      if (!brick.isDestroyed) brick.draw(canvas);
    }
    for (final fpu in _fallingPowerUps) {
      fpu.draw(canvas);
    }
    for (final p in _particles) {
      p.draw(canvas);
    }
    _paddle.draw(canvas);
    for (final ball in _balls) {
      ball.draw(canvas);
    }
  }
}

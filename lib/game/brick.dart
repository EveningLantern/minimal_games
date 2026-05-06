import 'dart:ui';
import 'package:flutter/painting.dart';
import '../theme/app_colors.dart';

// ─────────────────────────────────────────
// Power-up type carried by a special brick.
// Exactly 1-in-10 bricks are power-up bricks.
// ─────────────────────────────────────────
enum PowerUpType {
  none,
  extraLife,    // clay heart floats up
  widePaddle,   // paddle stretches for 10 s
  multiBall,    // spawns a second ball
}

// ─────────────────────────────────────────
// Brick
// ─────────────────────────────────────────
class Brick {
  Brick({
    required this.rect,
    required this.color,
    this.scoreValue = 10,
    this.hp = 1,
    this.powerUp = PowerUpType.none,
  });

  // ── Pre-allocated paints ──
  static final Paint _bodyPaint = Paint();
  static final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  static final Paint _specPaint = Paint()
    ..color = const Color(0x55FFFFFF)
    ..style = PaintingStyle.fill;
  static final Paint _hpPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  /// The points awarded for breaking this brick.
  final int scoreValue;

  /// Axis-aligned bounding box used for AABB collision.
  Rect rect;

  /// Base fill color — cycled from [AppColors.brickColors].
  final Color color;

  /// Hit points. Brick is destroyed when hp reaches 0.
  int hp;

  /// Power-up awarded when this brick is destroyed.
  final PowerUpType powerUp;

  /// Whether this brick has been fully destroyed.
  bool get isDestroyed => hp <= 0;

  /// Whether this is a power-up brick (affects glow rendering).
  bool get hasPowerUp => powerUp != PowerUpType.none;

  // ──────────────────────────────────────
  // Flash animation
  // Brick flashes to white for 50 ms on hit.
  // ──────────────────────────────────────

  /// Remaining flash duration in seconds. 0 = no flash.
  double _flashTimer = 0.0;
  static const double _flashDuration = 0.05; // 50 ms

  bool get isFlashing => _flashTimer > 0;

  /// Call on every brick hit to trigger the white-flash effect.
  void triggerFlash() => _flashTimer = _flashDuration;

  /// Advance flash timer. Call from the game loop with delta time.
  void updateFlash(double dt) {
    if (_flashTimer > 0) _flashTimer = (_flashTimer - dt).clamp(0.0, _flashDuration);
  }

  // ──────────────────────────────────────
  // Drawing
  // ──────────────────────────────────────

  void draw(Canvas canvas) {
    final radius = const Radius.circular(10);
    final rrect = RRect.fromRectAndRadius(rect, radius);

    final double flashProgress =
        isFlashing ? (_flashTimer / _flashDuration) : 0.0;
    final Color fillColor =
        Color.lerp(color, const Color(0xFFFFFFFF), flashProgress)!;

    final Color topColor = AppColors.brickHighlight(fillColor);
    final Color midColor = fillColor;
    final Color botColor = AppColors.brickShadowTone(fillColor);

    // Reuse static paint — shader must update per brick (position/color changes)
    _bodyPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [topColor, midColor, botColor],
      stops: const [0.0, 0.45, 1.0],
    ).createShader(rect);
    canvas.drawRRect(rrect, _bodyPaint);

    if (hasPowerUp) {
      _glowPaint.color = AppColors.powerUpGlow.withOpacity(0.55);
      canvas.drawRRect(rrect, _glowPaint);
    }

    if (!isFlashing) {
      final specRect = Rect.fromLTWH(
        rect.left + rect.width * 0.08,
        rect.top + rect.height * 0.1,
        rect.width * 0.28,
        rect.height * 0.22,
      );
      canvas.drawOval(specRect, _specPaint);
    }

    if (hp > 1) {
      _hpPaint.color = botColor.withOpacity(0.4);
      final barY = rect.bottom - 4;
      canvas.drawLine(
        Offset(rect.left + 6, barY),
        Offset(rect.right - 6, barY),
        _hpPaint,
      );
    }
  }
}

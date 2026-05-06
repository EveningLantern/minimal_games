import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/painting.dart';

// ─────────────────────────────────────────
// Ball
// ─────────────────────────────────────────
/// Represents a single game ball.
/// Multiple balls can exist simultaneously (multi-ball power-up).
class Ball {
  Ball({
    required this.position,
    required this.velocity,
    this.radius = 10.0,
  });

  // ── Pre-allocated paints (never create Paint() inside draw()) ──
  static final Paint _shadowPaint = Paint()
    ..color = const Color(0x18000000)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
  static final Paint _specPaint = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
  static final Paint _spherePaint = Paint();

  /// Center position of the ball in game-space pixels.
  Offset position;

  /// Current velocity vector in pixels per second.
  Offset velocity;

  /// Radius in pixels. Can be changed by the BigBall power-up.
  double radius;

  /// Whether this ball is still in play.
  /// Set to false when the ball exits the bottom of the screen.
  bool isActive = true;

  // ──────────────────────────────────────
  // Physics
  // ──────────────────────────────────────

  /// Advance ball position by [dt] seconds.
  void update(double dt) {
    if (!isActive) return;
    position = position + velocity * dt;
  }

  /// Reflect the horizontal velocity component (left/right wall bounce).
  void reflectX() => velocity = Offset(-velocity.dx, velocity.dy);

  /// Reflect the vertical velocity component (top wall / brick / paddle bounce).
  void reflectY() => velocity = Offset(velocity.dx, -velocity.dy);

  /// Current speed (magnitude of velocity vector) in px/s.
  double get speed => velocity.distance;

  /// Scales the velocity so the ball travels at exactly [newSpeed] px/s,
  /// preserving direction. Used after brick count milestones.
  void setSpeed(double newSpeed) {
    if (speed == 0) return;
    velocity = velocity / speed * newSpeed;
  }

  /// Nudges speed by [factor] (e.g. 1.05 = +5%).
  void scaleSpeed(double factor) => setSpeed(speed * factor);

  /// Ensures the ball never travels at a near-horizontal angle,
  /// which would create endless loops with no brick hits.
  void clampAngle() {
    const minVerticalRatio = 0.25; // |dy| / speed >= 25%
    final currentSpeed = speed;
    if (currentSpeed == 0) return;

    double dx = velocity.dx;
    double dy = velocity.dy;
    final absDy = dy.abs();

    if (absDy / currentSpeed < minVerticalRatio) {
      final sign = dy >= 0 ? 1.0 : -1.0;
      dy = sign * currentSpeed * minVerticalRatio;
      dx = math.sqrt(currentSpeed * currentSpeed - dy * dy) *
          (dx >= 0 ? 1.0 : -1.0);
      velocity = Offset(dx, dy);
    }
  }

  // ──────────────────────────────────────
  // Collision helpers
  // ──────────────────────────────────────

  /// Axis-aligned bounding box of the ball (for broad-phase checks).
  Rect get aabb => Rect.fromCircle(center: position, radius: radius);

  /// Returns true if this ball's circle overlaps [rect] (AABB brick test).
  bool overlapsRect(Rect rect) {
    // Closest point on the rect to the ball center
    final closestX = position.dx.clamp(rect.left, rect.right);
    final closestY = position.dy.clamp(rect.top, rect.bottom);
    final dx = position.dx - closestX;
    final dy = position.dy - closestY;
    return (dx * dx + dy * dy) <= (radius * radius);
  }

  // ──────────────────────────────────────
  // Drawing
  // ──────────────────────────────────────

  void draw(Canvas canvas) {
    if (!isActive) return;

    final highlightOffset = Offset(
      position.dx - radius * 0.28,
      position.dy - radius * 0.28,
    );

    // Shader must be recreated when position/radius changes — unavoidable.
    _spherePaint.shader = const RadialGradient(
      center: Alignment(-0.35, -0.35),
      radius: 0.9,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFFE8A598),
        Color(0xFFC47A6A),
      ],
      stops: [0.0, 0.55, 1.0],
    ).createShader(Rect.fromCircle(center: position, radius: radius));

    canvas.drawCircle(position, radius, _spherePaint);
    canvas.drawCircle(
      position + Offset(radius * 0.25, radius * 0.3),
      radius * 0.85,
      _shadowPaint,
    );
    canvas.drawCircle(highlightOffset, radius * 0.22, _specPaint);
  }
}

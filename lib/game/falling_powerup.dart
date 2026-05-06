import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/painting.dart';

enum FallingPowerUpType { threeBall, widePaddle, bigBall }

/// A power-up capsule that falls from a destroyed brick.
/// Sways left-right as it falls. Collected on paddle overlap.
class FallingPowerUp {
  FallingPowerUp({required this.type, required Offset origin})
      : position = origin;

  final FallingPowerUpType type;
  Offset position;
  bool collected = false;

  static const double radius    = 14.0;
  static const double _fall     = 130.0; // px/s
  static const double _swayAmp  = 16.0;
  static const double _swayFreq = 1.6;   // Hz

  double _time = 0.0;

  /// Duration each type remains active once caught (seconds).
  static const Map<FallingPowerUpType, double> durations = {
    FallingPowerUpType.threeBall:  8.0,
    FallingPowerUpType.widePaddle: 10.0,
    FallingPowerUpType.bigBall:    7.0,
  };

  Color get color => switch (type) {
    FallingPowerUpType.threeBall  => const Color(0xFFA8C4D4),
    FallingPowerUpType.widePaddle => const Color(0xFFD4B896),
    FallingPowerUpType.bigBall    => const Color(0xFFC4A8D4),
  };

  String get _label => switch (type) {
    FallingPowerUpType.threeBall  => '3',
    FallingPowerUpType.widePaddle => '↔',
    FallingPowerUpType.bigBall    => '●',
  };

  void update(double dt) {
    _time += dt;
    final sway = math.sin(_time * _swayFreq * math.pi * 2) * _swayAmp * dt;
    position = Offset(position.dx + sway, position.dy + _fall * dt);
  }

  bool overlapsRect(Rect rect) {
    final cx = position.dx.clamp(rect.left, rect.right);
    final cy = position.dy.clamp(rect.top, rect.bottom);
    final dx = position.dx - cx;
    final dy = position.dy - cy;
    return dx * dx + dy * dy <= radius * radius;
  }

  void draw(Canvas canvas) {
    final c = color;
    final bounds = Rect.fromCircle(center: position, radius: radius);

    // Outer glow
    canvas.drawCircle(position, radius + 5,
        Paint()
          ..color = c.withOpacity(0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));

    // Body
    canvas.drawCircle(
        position, radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            radius: 0.85,
            colors: [Color.lerp(c, const Color(0xFFFFFFFF), 0.5)!, c],
          ).createShader(bounds));

    // Label
    final tp = TextPainter(
      text: TextSpan(
        text: _label,
        style: const TextStyle(
          color: Color(0xFF5A4E47),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas,
        Offset(position.dx - tp.width / 2, position.dy - tp.height / 2));
  }
}

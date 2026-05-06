import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/painting.dart';

class Particle {
  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    this.maxLife = 0.30,
    this.startRadius = 5.0,
  }) : _life = maxLife;

  Offset position;
  final Offset velocity;
  final Color color;
  final double maxLife;
  final double startRadius;
  double _life;

  // ── Reused paint — color is mutated each draw, not reallocated ──
  static final Paint _paint = Paint()..style = PaintingStyle.fill;

  double get lifeRatio => (_life / maxLife).clamp(0.0, 1.0);
  bool get isDead => _life <= 0;

  void update(double dt) {
    if (isDead) return;
    _life -= dt;
    position = position + velocity * dt;
  }

  void draw(Canvas canvas) {
    if (isDead) return;
    final t = lifeRatio;
    _paint.color = color.withOpacity(t.clamp(0.0, 1.0));
    canvas.drawCircle(position, startRadius * t, _paint);
  }
}

class TextParticle extends Particle {
  TextParticle({
    required super.position,
    required super.velocity,
    required super.color,
    required this.text,
    super.maxLife = 0.60,
  });

  final String text;

  @override
  void draw(Canvas canvas) {
    if (isDead) return;
    final t = lifeRatio;

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withOpacity(t.clamp(0.0, 1.0)),
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFamily: 'Nunito',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    canvas.save();
    canvas.translate(position.dx - textPainter.width / 2, position.dy - textPainter.height / 2);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();
  }
}

abstract final class ParticleEmitter {
  static final _rng = math.Random();

  /// 8-particle radial burst from [origin] for brick break.
  static List<Particle> brickBurst({
    required Offset origin,
    required Color baseColor,
    int count = 8,
    double speed = 180.0,
  }) {
    final particles = <Particle>[];
    const twoPi = math.pi * 2;
    for (int i = 0; i < count; i++) {
      final angle = (twoPi / count) * i + (_rng.nextDouble() - 0.5) * 0.4;
      final s = speed * (0.7 + _rng.nextDouble() * 0.6);
      final Color c = _rng.nextBool()
          ? Color.lerp(baseColor, const Color(0xFFFFFFFF), _rng.nextDouble() * 0.35)!
          : Color.lerp(baseColor, const Color(0xFF5A4E47), _rng.nextDouble() * 0.20)!;
      particles.add(Particle(
        position: origin,
        velocity: Offset(math.cos(angle) * s, math.sin(angle) * s),
        color: c,
        maxLife: 0.25 + _rng.nextDouble() * 0.10,
        startRadius: 4.0 + _rng.nextDouble() * 3.0,
      ));
    }
    return particles;
  }

  /// Single particle that floats upward — used for power-up feedback.
  static Particle floatingIcon({
    required Offset origin,
    required Color color,
    double maxLife = 0.90,
  }) =>
      Particle(
        position: origin,
        velocity: const Offset(0, -80),
        color: color,
        maxLife: maxLife,
        startRadius: 8.0,
      );

  /// Score text floating popup
  static TextParticle floatingScore({
    required Offset origin,
    required int score,
    required Color color,
  }) =>
      TextParticle(
        position: origin,
        velocity: const Offset(0, -50), // 30px in 600ms = 50px/s
        color: color,
        text: '+$score',
        maxLife: 0.60,
      );
}

import 'dart:ui';
import 'package:flutter/painting.dart';
import '../theme/app_colors.dart';

// ─────────────────────────────────────────
// Paddle
// ─────────────────────────────────────────
class Paddle {
  Paddle({
    required this.screenWidth,
    required this.screenHeight,
    double? startWidth,
    double? startHeight,
    double? startY,
  })  : _normalWidth = startWidth ?? screenWidth * 0.22,
        height = startHeight ?? 18.0,
        y = startY ?? screenHeight * 0.88 {
    _currentWidth = _normalWidth;
    x = (screenWidth - _currentWidth) / 2;
  }

  // ── Pre-allocated paints ──
  static final Paint _shadowPaint = Paint()
    ..color = const Color(0x4D000000)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
  static final Paint _bodyPaint = Paint();
  static final Paint _highlightPaint = Paint()
    ..color = const Color(0x26FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;
  static final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  // ──────────────────────────────────────
  // Geometry
  // ──────────────────────────────────────

  final double screenWidth;
  final double screenHeight;

  /// Left edge of the paddle in game-space pixels.
  double x = 0;

  /// Top edge of the paddle in game-space pixels.
  final double y;

  /// Current rendered width (changes during wide power-up).
  late double _currentWidth;

  /// Normal (default) width.
  final double _normalWidth;

  /// Wide power-up width.
  double get _wideWidth => (_normalWidth * _wideMultiplier).clamp(0, screenWidth * 0.88);

  /// Paddle height — fixed.
  final double height;

  // ──────────────────────────────────────
  // Computed rects / center
  // ──────────────────────────────────────

  double get width => _currentWidth;

  Rect get rect => Rect.fromLTWH(x, y, _currentWidth, height);

  RRect get rrect => RRect.fromRectAndRadius(
        rect,
        const Radius.circular(20), // pill shape
      );

  /// Center X of the paddle.
  double get centerX => x + _currentWidth / 2;

  // ──────────────────────────────────────
  // Wide power-up state
  // ──────────────────────────────────────

  bool _isWide = false;
  double _wideTimer = 0.0;
  double _wideMultiplier = 1.8;
  static const double _wideDuration = 10.0;

  bool get isWide => _isWide;
  double get wideTimeRemaining => _isWide ? _wideTimer : 0.0;

  /// Activates wide-paddle. [multiplier] defaults to 1.8× (falling power-up).
  void activateWide({double multiplier = 1.8}) {
    _wideMultiplier = multiplier;
    _isWide = true;
    _wideTimer = _wideDuration;
    _expandWidth();
  }

  void deactivateWide() {
    _isWide = false;
    _resetWidth();
  }

  void _expandWidth() {
    final prevCenter = centerX;
    _currentWidth = _wideWidth;
    x = (prevCenter - _currentWidth / 2).clamp(0, screenWidth - _currentWidth);
  }

  void _resetWidth() {
    final prevCenter = centerX;
    _currentWidth = _normalWidth;
    x = (prevCenter - _currentWidth / 2).clamp(0, screenWidth - _currentWidth);
  }

  // ──────────────────────────────────────
  // Movement
  // ──────────────────────────────────────

  /// Moves the paddle by [dx] pixels, constrained to the screen bounds.
  void move(double dx) {
    x = (x + dx).clamp(0.0, screenWidth - _currentWidth);
  }

  /// Snaps the paddle center to an absolute X position.
  void moveTo(double targetCenterX) {
    x = (targetCenterX - _currentWidth / 2)
        .clamp(0.0, screenWidth - _currentWidth);
  }

  // ──────────────────────────────────────
  // Update
  // ──────────────────────────────────────

  void update(double dt) {
    if (_isWide) {
      _wideTimer -= dt;
      if (_wideTimer <= 0) {
        _isWide = false;
        _resetWidth();
      }
    }
  }

  // ──────────────────────────────────────
  // Drawing — neumorphic pill
  // ──────────────────────────────────────

  void draw(Canvas canvas) {
    const Color paddleColor = Color(0xFF3D2B1F);
    final Color baseColor = _isWide
        ? Color.lerp(paddleColor, AppColors.accentBlue, 0.3)!
        : paddleColor;

    canvas.drawRRect(rrect.shift(const Offset(0, 8)), _shadowPaint);

    _bodyPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(baseColor, const Color(0xFFFFFFFF), 0.1)!,
        baseColor,
      ],
    ).createShader(rect);
    canvas.drawRRect(rrect, _bodyPaint);

    canvas.drawLine(
      Offset(x + _currentWidth * 0.15, y + 2.5),
      Offset(x + _currentWidth * 0.85, y + 2.5),
      _highlightPaint,
    );

    if (_isWide) {
      _glowPaint.color = AppColors.accentBlue.withOpacity(0.5);
      canvas.drawRRect(rrect, _glowPaint);
    }
  }

  // ──────────────────────────────────────
  // Ball launch helper
  // ──────────────────────────────────────

  /// Returns the position where a resting ball should sit atop the paddle.
  Offset ballRestPosition(double ballRadius) =>
      Offset(centerX, y - ballRadius - 1);

  /// Computes a bounce angle based on where the ball hit the paddle.
  /// Returns a unit vector pointing in the new ball direction.
  /// - Center hit → straight up.
  /// - Edge hit → angled (max ±60°).
  Offset computeBounceDirection(double ballCenterX) {
    const maxAngleDeg = 60.0;
    final relativeX =
        ((ballCenterX - centerX) / (_currentWidth / 2)).clamp(-1.0, 1.0);
    final angleRad =
        relativeX * (maxAngleDeg * 3.14159265358979 / 180.0);
    return Offset(
      // dx: horizontal component from angle
      relativeX.abs() < 0.01 ? 0.0 : (relativeX > 0 ? 1.0 : -1.0) *
          (angleRad.abs() / (maxAngleDeg * 3.14159265358979 / 180.0)),
      -1.0, // always going upward
    );
  }
}

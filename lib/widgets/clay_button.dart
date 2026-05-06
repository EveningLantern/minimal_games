import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A fully neumorphic "soft clay" button with:
/// - AnimatedScale press (0.95 → 1.0) with spring physics
/// - Pressed/unpressed shadow states (raised ↔ inset)
/// - HapticFeedback.lightImpact() on every tap
/// - Configurable size: [ClayButtonSize.large] and [ClayButtonSize.medium]
///
/// Usage:
/// ```dart
/// ClayButton(
///   label: 'PLAY',
///   onTap: () => Navigator.pushNamed(context, '/game'),
///   size: ClayButtonSize.large,
/// )
/// ```
enum ClayButtonSize { large, medium }

class ClayButton extends StatefulWidget {
  const ClayButton({
    super.key,
    required this.label,
    required this.onTap,
    this.size = ClayButtonSize.medium,
    this.color,
    this.icon,
    this.width,
  });

  /// The text displayed on the button.
  final String label;

  /// Callback invoked after the press animation completes.
  final VoidCallback onTap;

  /// Controls font size, padding and border radius. Defaults to medium.
  final ClayButtonSize size;

  /// Background color. Defaults to [AppColors.surface].
  final Color? color;

  /// Optional leading icon rendered before [label].
  final Widget? icon;

  /// Optional fixed width. When null the button sizes to its content.
  final double? width;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );

    // Spring-back curve on release gives the tactile "clay pop" feel
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
        reverseCurve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    setState(() => _pressed = true);
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    _release();
    widget.onTap();
  }

  void _handleTapCancel() => _release();

  void _release() {
    setState(() => _pressed = false);
    _controller.reverse();
  }

  // ─────────────────────────────────────────
  // Size-dependent values
  // ─────────────────────────────────────────

  double get _borderRadius =>
      widget.size == ClayButtonSize.large ? 28.0 : 20.0;

  EdgeInsets get _padding => widget.size == ClayButtonSize.large
      ? const EdgeInsets.symmetric(horizontal: 48, vertical: 18)
      : const EdgeInsets.symmetric(horizontal: 28, vertical: 13);

  TextStyle get _textStyle => widget.size == ClayButtonSize.large
      ? AppTextStyles.buttonLarge
      : AppTextStyles.buttonMedium;

  // ─────────────────────────────────────────
  // Shadow states
  // ─────────────────────────────────────────

  List<BoxShadow> get _shadows =>
      _pressed ? AppColors.neumorphicPressedShadows : AppColors.neumorphicShadows;

  // ─────────────────────────────────────────
  // Gradient — slight top highlight
  // ─────────────────────────────────────────

  LinearGradient _buildGradient(Color base) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(base, const Color(0xFFFFFFFF), _pressed ? 0.05 : 0.14)!,
          Color.lerp(base, AppColors.textPrimary, _pressed ? 0.06 : 0.03)!,
        ],
      );

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.color ?? AppColors.surface;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: widget.width,
          padding: _padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_borderRadius),
            gradient: _buildGradient(baseColor),
            boxShadow: _shadows,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                widget.icon!,
                const SizedBox(width: 10),
              ],
              Text(widget.label, style: _textStyle),
            ],
          ),
        ),
      ),
    );
  }
}

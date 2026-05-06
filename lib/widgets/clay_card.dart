import 'package:flutter/widgets.dart';
import '../theme/app_colors.dart';

/// A reusable neumorphic "soft clay" card container.
///
/// Renders an elevated surface with:
/// - Warm parchment / surface fill
/// - Neumorphic double-shadow (dark bottom-right + light top-left)
/// - Minimum border radius of 20px (configurable)
/// - Optional subtle inner top-light gradient
///
/// Usage:
/// ```dart
/// ClayCard(
///   child: Text('Hello'),
/// )
/// ```
class ClayCard extends StatelessWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
    this.color,
    this.useInnerLight = true,
    this.shadows,
    this.width,
    this.height,
  });

  /// Content inside the card.
  final Widget child;

  /// Padding applied around the [child]. Defaults to 20 on all sides.
  final EdgeInsetsGeometry padding;

  /// Corner radius of the card. Minimum enforced by design system is 20.
  final double borderRadius;

  /// Background fill color. Defaults to [AppColors.surface].
  final Color? color;

  /// When true, adds a subtle top→bottom inner gradient that simulates
  /// overhead light bouncing off the clay surface. Defaults to true.
  final bool useInnerLight;

  /// Override the default neumorphic shadows list.
  final List<BoxShadow>? shadows;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius < 20 ? 20.0 : borderRadius;
    final baseColor = color ?? AppColors.surface;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(effectiveRadius),
        color: baseColor,
        gradient: useInnerLight
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(baseColor, const Color(0xFFFFFFFF), 0.12)!,
                  Color.lerp(baseColor, AppColors.textPrimary, 0.04)!,
                ],
              )
            : null,
        boxShadow: shadows ?? AppColors.neumorphicShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

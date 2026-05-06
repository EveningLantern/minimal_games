import 'dart:ui';

import 'package:flutter/painting.dart';

/// Defines the complete "Soft Clay" color palette for the Brick Breaker game.
/// All colors are carefully chosen to maintain the warm, tactile aesthetic.
abstract final class AppColors {
  // ─────────────────────────────────────────
  // Core Palette
  // ─────────────────────────────────────────

  /// Warm parchment — primary background
  static const Color background = Color(0xFFEDE8E3);

  /// Off-white clay — surface / card background
  static const Color surface = Color(0xFFF5F0EC);

  /// Dusty rose — primary accent
  static const Color accentPink = Color(0xFFE8A598);

  /// Mist blue — secondary accent
  static const Color accentBlue = Color(0xFFA8C4D4);

  /// Warm sand — tertiary accent
  static const Color accentSand = Color(0xFFD4B896);

  /// Warm espresso — primary text
  static const Color textPrimary = Color(0xFF5A4E47);

  /// Soft taupe — muted / secondary text
  static const Color textMuted = Color(0xFF9E9189);

  // ─────────────────────────────────────────
  // Neumorphic Shadow Pair
  // Used consistently as BoxShadow lists across all clay elements.
  // ─────────────────────────────────────────

  /// Dark shadow — cast down-right to simulate depth
  static const Color shadowDark = Color(0x14000000); // rgba(0,0,0,0.08)

  /// Light shadow — cast up-left to simulate raised surface
  static const Color shadowLight = Color(0xE6FFFFFF); // rgba(255,255,255,0.9)

  // ─────────────────────────────────────────
  // Brick Colors (cycle through palette)
  // ─────────────────────────────────────────

  static const List<Color> brickColors = [
    accentPink,        // 5pts
    accentBlue,        // 10pts
    accentSand,        // 15pts
    Color(0xFFA8C4A8), // sage green (25pts)
    Color(0xFFC4A8D4), // soft lavender (50pts)
  ];

  static const List<int> brickScores = [5, 10, 15, 25, 50];

  /// Slight tint lighter than a given brick color — for the top-light shading
  static Color brickHighlight(Color base) => Color.lerp(base, surface, 0.35)!;

  /// Slight tint darker than a given brick color — for the bottom shadow
  static Color brickShadowTone(Color base) =>
      Color.lerp(base, textPrimary, 0.18)!;

  // ─────────────────────────────────────────
  // Power-up Glow
  // ─────────────────────────────────────────

  /// Golden warm glow for power-up bricks
  static const Color powerUpGlow = Color(0xFFE8D06A);

  // ─────────────────────────────────────────
  // Overlay / HUD
  // ─────────────────────────────────────────

  /// Frosted-glass HUD background
  static const Color hudBackground = Color(
    0xCCF5F0EC,
  ); // surface at 80% opacity

  /// Barrier / divider line
  static const Color divider = Color(0x1A5A4E47); // textPrimary at 10%

  // ─────────────────────────────────────────
  // Standard Neumorphic BoxShadow list
  // Import this wherever you need clay depth.
  // ─────────────────────────────────────────
  static List<BoxShadow> get neumorphicShadows => const [
    BoxShadow(color: shadowDark, offset: Offset(4, 4), blurRadius: 12),
    BoxShadow(color: shadowLight, offset: Offset(-3, -3), blurRadius: 8),
  ];

  /// Inset / pressed state — shadows flip direction
  static List<BoxShadow> get neumorphicPressedShadows => const [
    BoxShadow(color: shadowDark, offset: Offset(2, 2), blurRadius: 6),
    BoxShadow(color: shadowLight, offset: Offset(-1, -1), blurRadius: 4),
  ];
}

import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// All text styles used throughout the Brick Breaker game.
/// Built on "Nunito" (display) and "Comfortaa" (UI) from Google Fonts.
abstract final class AppTextStyles {
  // ─────────────────────────────────────────
  // Display — Game title, level banners
  // Font: Comfortaa (rounded, playful, clay-feel)
  // ─────────────────────────────────────────

  /// Hero title on the Home Screen
  static TextStyle get displayLarge => GoogleFonts.comfortaa(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.1,
      );

  /// Section title / overlay headings (e.g. "Level Clear ✦")
  static TextStyle get displayMedium => GoogleFonts.comfortaa(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.2,
      );

  /// Sub-heading inside overlays or score cards
  static TextStyle get displaySmall => GoogleFonts.comfortaa(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  // ─────────────────────────────────────────
  // Body — General UI text
  // Font: Nunito (warm, rounded humanist)
  // ─────────────────────────────────────────

  /// Standard body copy
  static TextStyle get bodyLarge => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  /// Secondary body, descriptions
  static TextStyle get bodyMedium => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
        height: 1.5,
      );

  /// Caption / metadata text (date, rank labels)
  static TextStyle get bodySmall => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
        height: 1.4,
      );

  // ─────────────────────────────────────────
  // Button Labels
  // ─────────────────────────────────────────

  /// Primary CTA — large clay button ("PLAY")
  static TextStyle get buttonLarge => GoogleFonts.comfortaa(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 1.2,
      );

  /// Secondary pill buttons ("SCORES", "SETTINGS")
  static TextStyle get buttonMedium => GoogleFonts.comfortaa(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.8,
      );

  // ─────────────────────────────────────────
  // HUD Elements
  // ─────────────────────────────────────────

  /// Score / large numeric display in HUD
  static TextStyle get hudScore => GoogleFonts.nunito(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      );

  /// Level indicator in HUD
  static TextStyle get hudLabel => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.8,
      );

  // ─────────────────────────────────────────
  // Scores Screen
  // ─────────────────────────────────────────

  /// Rank number on the leaderboard card
  static TextStyle get scoreRank => GoogleFonts.comfortaa(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.accentPink,
      );

  /// Score value on the leaderboard card
  static TextStyle get scoreValue => GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      );

  /// Date metadata on the leaderboard card
  static TextStyle get scoreDate => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );

  // ─────────────────────────────────────────
  // Settings Screen
  // ─────────────────────────────────────────

  /// Settings option label
  static TextStyle get settingsLabel => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// Segmented control option label (Slow / Normal / Fast)
  static TextStyle get settingsSegment => GoogleFonts.comfortaa(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.4,
      );
}

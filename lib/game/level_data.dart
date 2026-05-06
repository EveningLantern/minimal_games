import 'dart:math' as math;
import '../game/brick.dart';
import '../theme/app_colors.dart';
import 'dart:ui';

// ─────────────────────────────────────────
// Grid cell descriptor
// ─────────────────────────────────────────
/// Describes a single cell in a brick layout grid.
/// [colorIndex] maps into [AppColors.brickColors].
/// [hp] = 0 means no brick at this cell.
class BrickCell {
  const BrickCell({
    this.colorIndex = 0,
    this.hp = 1,
    this.forcePowerUp = PowerUpType.none,
  });

  final int colorIndex;
  final int hp;

  /// Override power-up (used for boss bricks in later levels).
  final PowerUpType forcePowerUp;

  bool get isEmpty => hp == 0;

  static const BrickCell empty = BrickCell(hp: 0);
}

// ─────────────────────────────────────────
// Level definition
// ─────────────────────────────────────────
class LevelData {
  const LevelData({
    required this.id,
    required this.grid,
    this.label = '',
  });

  /// 1-based level number.
  final int id;

  /// 2D list [row][col] of [BrickCell]s. Rows rendered top → bottom.
  final List<List<BrickCell>> grid;

  /// Display name shown on the level-clear overlay.
  final String label;

  int get rows => grid.length;
  int get cols => grid.isEmpty ? 0 : grid[0].length;
}

// ─────────────────────────────────────────
// Level registry
// ─────────────────────────────────────────
abstract final class Levels {
  static const int totalLevels = 5;

  static LevelData get(int level) {
    switch (level) {
      case 1: return _level1;
      case 2: return _level2;
      case 3: return _level3;
      case 4: return _level4;
      case 5: return _level5;
      default: return _level1;
    }
  }

  // ── Shorthand aliases ──
  static const _e = BrickCell.empty;
  static const _p = BrickCell(colorIndex: 0);   // pink
  static const _b = BrickCell(colorIndex: 1);   // blue
  static const _s = BrickCell(colorIndex: 2);   // sand
  static const _l = BrickCell(colorIndex: 3);   // lavender
  static const _g = BrickCell(colorIndex: 4);   // sage
  static const _p2 = BrickCell(colorIndex: 0, hp: 2); // 2-hp pink
  static const _b2 = BrickCell(colorIndex: 1, hp: 2); // 2-hp blue
  static const _s2 = BrickCell(colorIndex: 2, hp: 2); // 2-hp sand

  // ─────────────────────────────────────────
  // Level 1 — "First Steps" — simple checkerboard
  // 6 cols × 5 rows, all 1-hp
  // ─────────────────────────────────────────
  static const LevelData _level1 = LevelData(
    id: 1,
    label: 'First Steps',
    grid: [
      [_p, _b, _s, _p, _b, _s],
      [_b, _s, _p, _b, _s, _p],
      [_s, _p, _b, _s, _p, _b],
      [_l, _g, _l, _g, _l, _g],
      [_g, _l, _g, _l, _g, _l],
    ],
  );

  // ─────────────────────────────────────────
  // Level 2 — "Stripes" — horizontal color bands
  // 7 cols × 6 rows
  // ─────────────────────────────────────────
  static const LevelData _level2 = LevelData(
    id: 2,
    label: 'Stripes',
    grid: [
      [_p, _p, _p, _p, _p, _p, _p],
      [_b, _b, _b, _b, _b, _b, _b],
      [_s, _s, _s, _s, _s, _s, _s],
      [_l, _l, _l, _l, _l, _l, _l],
      [_g, _g, _g, _g, _g, _g, _g],
      [_p, _p, _p, _p, _p, _p, _p],
    ],
  );

  // ─────────────────────────────────────────
  // Level 3 — "Diamond" — hollow diamond pattern
  // 7 cols × 7 rows
  // ─────────────────────────────────────────
  static const LevelData _level3 = LevelData(
    id: 3,
    label: 'Diamond',
    grid: [
      [_e,  _e,  _e,  _s,  _e,  _e,  _e],
      [_e,  _e,  _b,  _e,  _b,  _e,  _e],
      [_e,  _p,  _e,  _l,  _e,  _p,  _e],
      [_g,  _e,  _s,  _e,  _s,  _e,  _g],
      [_e,  _p,  _e,  _l,  _e,  _p,  _e],
      [_e,  _e,  _b,  _e,  _b,  _e,  _e],
      [_e,  _e,  _e,  _s,  _e,  _e,  _e],
    ],
  );

  // ─────────────────────────────────────────
  // Level 4 — "Castle" — fortress silhouette with 2-hp outer wall
  // 8 cols × 7 rows
  // ─────────────────────────────────────────
  static const LevelData _level4 = LevelData(
    id: 4,
    label: 'Castle',
    grid: [
      [_b2, _e,  _b2, _e,  _b2, _e,  _b2, _e ],
      [_b2, _b2, _b2, _b2, _b2, _b2, _b2, _b2],
      [_b2, _p,  _p,  _s,  _s,  _p,  _p,  _b2],
      [_b2, _l,  _e,  _e,  _e,  _e,  _l,  _b2],
      [_b2, _g,  _g,  _e,  _e,  _g,  _g,  _b2],
      [_b2, _b2, _b2, _e,  _e,  _b2, _b2, _b2],
      [_e,  _e,  _e,  _b2, _b2, _e,  _e,  _e ],
    ],
  );

  // ─────────────────────────────────────────
  // Level 5 — "Gauntlet" — dense full grid, mixed hp, boss row
  // 8 cols × 8 rows
  // ─────────────────────────────────────────
  static const LevelData _level5 = LevelData(
    id: 5,
    label: 'Gauntlet',
    grid: [
      [_s2, _s2, _s2, _s2, _s2, _s2, _s2, _s2],
      [_p2, _b,  _p2, _b,  _p2, _b,  _p2, _b ],
      [_b2, _p,  _l,  _p,  _l,  _p,  _l,  _b2],
      [_l,  _g,  _s,  _b,  _p,  _s,  _g,  _l ],
      [_l,  _g,  _s,  _b,  _p,  _s,  _g,  _l ],
      [_b2, _p,  _l,  _p,  _l,  _p,  _l,  _b2],
      [_p2, _b,  _p2, _b,  _p2, _b,  _p2, _b ],
      [_s2, _s2, _s2, _s2, _s2, _s2, _s2, _s2],
    ],
  );
}

// ─────────────────────────────────────────
// Brick builder
// ─────────────────────────────────────────
/// Converts a [LevelData] grid into a flat list of [Brick] objects
/// positioned within the game canvas.
///
/// [canvasWidth] / [canvasHeight] — game area dimensions.
/// [topOffset] — vertical offset below the HUD bar.
abstract final class BrickBuilder {
  static final _rng = math.Random();

  /// Returns a flat list of all bricks for [level].
  static List<Brick> build({
    required LevelData level,
    required double canvasWidth,
    required double canvasHeight,
    double topOffset = 80.0,
    double horizontalPadding = 12.0,
    double brickGap = 6.0,
  }) {
    final bricks = <Brick>[];

    final int cols = level.cols;
    final int rows = level.rows;
    if (cols == 0 || rows == 0) return bricks;

    final double totalGapW = brickGap * (cols - 1);
    final double brickW =
        (canvasWidth - horizontalPadding * 2 - totalGapW) / cols;
    final double brickH = brickW * 0.42; // aspect ratio ~2.4 : 1

    int brickIndex = 0;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final cell = level.grid[row][col];
        if (cell.isEmpty) {
          brickIndex++;
          continue;
        }

        final double left =
            horizontalPadding + col * (brickW + brickGap);
        final double top =
            topOffset + row * (brickH + brickGap);

        final int colorIdx = cell.colorIndex % AppColors.brickColors.length;
        final Color baseColor = AppColors.brickColors[colorIdx];
        final int scoreValue = AppColors.brickScores[colorIdx];

        // 1-in-10 chance of power-up (only on 1-hp bricks, unless forced)
        PowerUpType powerUp = cell.forcePowerUp;
        if (powerUp == PowerUpType.none && cell.hp == 1) {
          if (_rng.nextInt(10) == 0) {
            powerUp = PowerUpType.values[1 + _rng.nextInt(3)]; // skip .none
          }
        }

        bricks.add(Brick(
          rect: Rect.fromLTWH(left, top, brickW, brickH),
          color: baseColor,
          scoreValue: scoreValue,
          hp: cell.hp,
          powerUp: powerUp,
        ));

        brickIndex++;
      }
    }

    return bricks;
  }
}

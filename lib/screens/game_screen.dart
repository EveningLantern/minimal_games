import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/game_engine.dart';
import '../game/falling_powerup.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/clay_button.dart';
import '../widgets/clay_card.dart';
import '../utils/storage.dart';

// ─────────────────────────────────────────
// GameScreen
// ─────────────────────────────────────────
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {

  GameEngine? _engine;
  bool _engineReady = false;

  // Score roll animation
  int _scoreFrom = 0;
  int _scoreTo   = 0;

  // Lives shake animation
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;
  int _prevLives = 3;

  // Launch hint pulse
  late final AnimationController _hintCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -7.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -7.0, end: 7.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 7.0, end: -5.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 5.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeOut));

    _hintCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_engineReady) {
      _engineReady = true;
      final size = MediaQuery.of(context).size;
      _engine = GameEngine(
        vsync: this,
        screenWidth: size.width,
        screenHeight: size.height,
        onStateChanged: _onUpdate,
        onGameOver: (score) => AppStorage.addScore(score),
      );

      // Load persistent high score
      AppStorage.getHighScore().then((v) {
        if (mounted) _engine?.setHighScore(v);
      });

      _engine!.startGame();
      _prevLives = _engine!.lives;
    }
  }

  void _onUpdate() {
    if (!mounted) return;
    // Always call setState when onStateChanged fires.
    // onStateChanged is only called by the engine on actual state transitions
    // (launch, pause, level complete, game over, life lost) — never per-tick.
    // The canvas repaints independently via repaintNotifier.
    final e = _engine!;
    if (e.lives < _prevLives) _shakeCtrl.forward(from: 0);
    _prevLives = e.lives;
    if (e.score != _scoreTo) {
      _scoreFrom = _scoreTo;
      _scoreTo = e.score;
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _engine?.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shakeCtrl.dispose();
    _hintCtrl.dispose();
    _engine?.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final engine = _engine;
    if (engine == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }

    final inGame = engine.state == GameState.playing ||
        engine.state == GameState.launching;

    return PopScope(
      canPop: !inGame,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && inGame) engine.pause();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) => engine.handleDragUpdate(d.delta.dx),
          onTap: () {
            if (engine.state == GameState.launching) engine.launchBall();
          },
          child: Stack(
            children: [
              // ── Canvas — wrapped in RepaintBoundary so it never
              //    forces the HUD/overlays to repaint on every frame ──
              RepaintBoundary(
                child: CustomPaint(
                  painter: _GamePainter(
                    engine: engine,
                    repaint: engine.repaintNotifier,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),

              // ── HUD ──
              if (inGame) _buildHUD(engine),

              // ── Pause button ──
              if (engine.state == GameState.playing) _buildPauseBtn(engine),

              // ── Launch hint ──
              if (engine.state == GameState.launching) _buildLaunchHint(),

              // ── Power-up timer pills ──
              if (inGame) _buildPowerUpPills(engine),

              // ── Overlays ──
              if (engine.state == GameState.paused)
                _buildPauseOverlay(engine),
              if (engine.state == GameState.levelComplete)
                _buildLevelCompleteOverlay(engine),
              if (engine.state == GameState.gameOver)
                _buildGameOverOverlay(engine),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // HUD
  // ─────────────────────────────────────────

  Widget _buildHUD(GameEngine engine) {
    final top = MediaQuery.of(context).padding.top + 8;
    return Positioned(
      top: top, left: 12, right: 12,
      child: ClayCard(
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _hudItem('LEVEL', '${engine.currentLevel}', CrossAxisAlignment.start),
            _hudItem('BEST', '${engine.highScore}', CrossAxisAlignment.center),
            _hudScoreItem(engine),
            _hudLivesItem(engine),
          ],
        ),
      ),
    );
  }

  Widget _hudItem(String label, String value, CrossAxisAlignment align) {
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.hudLabel),
        const SizedBox(height: 2),
        Text(value, style: AppTextStyles.hudScore),
      ],
    );
  }

  Widget _hudScoreItem(GameEngine engine) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('SCORE', style: AppTextStyles.hudLabel),
        const SizedBox(height: 2),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: _scoreFrom, end: _scoreTo),
          duration: const Duration(milliseconds: 380),
          builder: (_, v, __) => Text('$v', style: AppTextStyles.hudScore),
        ),
      ],
    );
  }

  Widget _hudLivesItem(GameEngine engine) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('LIVES', style: AppTextStyles.hudLabel),
        const SizedBox(height: 2),
        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) =>
              Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final on = i < engine.lives;
              return Padding(
                padding: const EdgeInsets.only(left: 3),
                child: Icon(
                  on ? Icons.favorite : Icons.favorite_border,
                  color: on ? AppColors.accentPink : AppColors.textMuted,
                  size: 17,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // Pause button
  // ─────────────────────────────────────────

  Widget _buildPauseBtn(GameEngine engine) {
    final top = MediaQuery.of(context).padding.top + 74;
    return Positioned(
      top: top, right: 16,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          engine.pause();
        },
        child: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppColors.neumorphicShadows,
          ),
          child: const Icon(Icons.pause_rounded,
              color: AppColors.textPrimary, size: 20),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Launch hint
  // ─────────────────────────────────────────

  Widget _buildLaunchHint() {
    return Positioned(
      bottom: 160, left: 0, right: 0,
      child: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _hintCtrl, curve: Curves.easeInOut),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface.withOpacity(0.88),
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppColors.neumorphicShadows,
            ),
            child: Text('Tap anywhere to launch',
                style: AppTextStyles.bodyMedium),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Overlays
  // ─────────────────────────────────────────

  Widget _overlayShell({required Widget child}) {
    return Container(
      color: AppColors.background.withOpacity(0.72),
      alignment: Alignment.center,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.75, end: 1.0),
        duration: const Duration(milliseconds: 380),
        curve: Curves.elasticOut,
        builder: (_, s, c) => Transform.scale(scale: s, child: c),
        child: child,
      ),
    );
  }

  Widget _buildPauseOverlay(GameEngine engine) {
    return _overlayShell(
      child: ClayCard(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Paused', style: AppTextStyles.displayMedium),
            const SizedBox(height: 8),
            Text('Score: ${engine.score}', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 24),
            ClayButton(
              label: 'RESUME',
              size: ClayButtonSize.large,
              width: 200,
              onTap: engine.resume,
            ),
            const SizedBox(height: 12),
            ClayButton(
              label: 'QUIT',
              size: ClayButtonSize.medium,
              width: 200,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCompleteOverlay(GameEngine engine) {
    return _overlayShell(
      child: ClayCard(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Level Clear ✦', style: AppTextStyles.displayMedium),
            const SizedBox(height: 8),
            Text('Score: ${engine.score}', style: AppTextStyles.bodyLarge),
            const SizedBox(height: 24),
            ClayButton(
              label: 'NEXT LEVEL',
              size: ClayButtonSize.large,
              width: 220,
              onTap: engine.nextLevel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(GameEngine engine) {
    return _overlayShell(
      child: ClayCard(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Game Over', style: AppTextStyles.displayMedium),
            const SizedBox(height: 8),
            Text('Final Score: ${engine.score}',
                style: AppTextStyles.bodyLarge),
            Text('Best: ${engine.highScore}',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.accentSand)),
            const SizedBox(height: 24),
            ClayButton(
              label: 'TRY AGAIN',
              size: ClayButtonSize.large,
              width: 220,
              onTap: engine.retryGame,
            ),
            const SizedBox(height: 12),
            ClayButton(
              label: 'HOME',
              size: ClayButtonSize.medium,
              width: 220,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Power-up HUD pills
  // ─────────────────────────────────────────

  Widget _buildPowerUpPills(GameEngine engine) {
    final timers = engine.activePowerUpTimers;
    if (timers.isEmpty) return const SizedBox.shrink();
    final top = MediaQuery.of(context).padding.top + 78;
    return Positioned(
      top: top, left: 12, right: 12,
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: timers.entries.map((e) {
          final maxDur = FallingPowerUp.durations[e.key]!;
          return _PowerUpPill(
            type: e.key,
            remaining: e.value.clamp(0.0, maxDur),
            maxDuration: maxDur,
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────
// GamePainter
// ─────────────────────────────────────────

class _GamePainter extends CustomPainter {
  const _GamePainter({required this.engine, required Listenable repaint})
      : super(repaint: repaint);
  final GameEngine engine;

  // ── Background paints hoisted — never allocated inside paint() ──
  static final Paint _bgPaint = Paint()..color = AppColors.background;
  static final Paint _blobPaint = Paint()
    ..color = const Color(0xFFE2DBD5)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);
    engine.draw(canvas, size);
  }

  void _paintBackground(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, _bgPaint);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.88, size.height * 0.09),
        width: size.width * 0.62,
        height: size.height * 0.21,
      ),
      _blobPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.13, size.height * 0.91),
        width: size.width * 0.56,
        height: size.height * 0.17,
      ),
      _blobPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GamePainter old) => true;
}

// ─────────────────────────────────────────
// _PowerUpPill
// ─────────────────────────────────────────

class _PowerUpPill extends StatelessWidget {
  const _PowerUpPill({
    required this.type,
    required this.remaining,
    required this.maxDuration,
  });

  final FallingPowerUpType type;
  final double remaining;
  final double maxDuration;

  String get _label => switch (type) {
    FallingPowerUpType.threeBall  => '3-Ball',
    FallingPowerUpType.widePaddle => 'Wide',
    FallingPowerUpType.bigBall    => 'Big Ball',
  };

  Color get _color => switch (type) {
    FallingPowerUpType.threeBall  => const Color(0xFFA8C4D4),
    FallingPowerUpType.widePaddle => const Color(0xFFD4B896),
    FallingPowerUpType.bigBall    => const Color(0xFFC4A8D4),
  };

  @override
  Widget build(BuildContext context) {
    final progress = (remaining / maxDuration).clamp(0.0, 1.0);
    final c = _color;

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.92),
        borderRadius: BorderRadius.circular(13),
        boxShadow: AppColors.neumorphicShadows,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Color dot
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          // Label
          Text(_label, style: AppTextStyles.hudLabel),
          const SizedBox(width: 6),
          // Shrinking bar
          SizedBox(
            width: 36, height: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Stack(children: [
                Container(color: AppColors.divider),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}


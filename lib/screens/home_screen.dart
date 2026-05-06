import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/clay_button.dart';
import '../widgets/clay_card.dart';
import '../utils/storage.dart';
import 'game_screen.dart';
import 'scores_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {

  late final AnimationController _floatCtrl;
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final hs = await AppStorage.getHighScore();
    if (mounted) setState(() => _highScore = hs);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  void _goPlay() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    ).then((_) => _loadHighScore());
  }

  void _goScores() {
    HapticFeedback.lightImpact();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ScoresScreen()));
  }

  void _goSettings() {
    HapticFeedback.lightImpact();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Floating background spheres ──
          ..._buildSpheres(size),

          // ── Main content ──
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: size.height * 0.08),

                    // Title
                    Text('Clay', style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.accentPink,
                    )),
                    Text('Break', style: AppTextStyles.displayLarge),
                    const SizedBox(height: 6),
                    Text('A soft brick breaker', style: AppTextStyles.bodyMedium),

                    SizedBox(height: size.height * 0.07),

                    // High score card
                    ClayCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.emoji_events_rounded,
                              color: AppColors.accentSand, size: 22),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('BEST SCORE',
                                  style: AppTextStyles.hudLabel),
                              Text('$_highScore',
                                  style: AppTextStyles.hudScore),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: size.height * 0.06),

                    // PLAY button
                    ClayButton(
                      label: 'PLAY',
                      size: ClayButtonSize.large,
                      width: 220,
                      color: AppColors.accentPink.withOpacity(0.25),
                      onTap: _goPlay,
                    ),

                    const SizedBox(height: 20),

                    // Secondary buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClayButton(
                          label: 'SCORES',
                          size: ClayButtonSize.medium,
                          width: 120,
                          onTap: _goScores,
                        ),
                        const SizedBox(width: 14),
                        ClayButton(
                          label: 'SETTINGS',
                          size: ClayButtonSize.medium,
                          width: 120,
                          onTap: _goSettings,
                        ),
                      ],
                    ),

                    SizedBox(height: size.height * 0.06),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating spheres ──

  List<Widget> _buildSpheres(Size size) {
    const configs = [
      _SphereConfig(cx: 0.15, cy: 0.18, r: 38, phase: 0.0,
          color: AppColors.accentPink),
      _SphereConfig(cx: 0.85, cy: 0.30, r: 28, phase: 2.1,
          color: AppColors.accentBlue),
      _SphereConfig(cx: 0.72, cy: 0.78, r: 44, phase: 1.0,
          color: AppColors.accentSand),
      _SphereConfig(cx: 0.22, cy: 0.70, r: 22, phase: 3.2,
          color: AppColors.accentBlue),
    ];

    return configs.map((cfg) {
      return AnimatedBuilder(
        animation: _floatCtrl,
        builder: (_, __) {
          final dy = math.sin(
                  (_floatCtrl.value * math.pi * 2) + cfg.phase) *
              14.0;
          return Positioned(
            left: size.width * cfg.cx - cfg.r,
            top: size.height * cfg.cy - cfg.r + dy,
            child: _SoftSphere(radius: cfg.r, color: cfg.color),
          );
        },
      );
    }).toList();
  }
}

class _SphereConfig {
  const _SphereConfig(
      {required this.cx,
      required this.cy,
      required this.r,
      required this.phase,
      required this.color});
  final double cx, cy, r, phase;
  final Color color;
}

class _SoftSphere extends StatelessWidget {
  const _SoftSphere({required this.radius, required this.color});
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.4),
          radius: 0.85,
          colors: [
            Color.lerp(color, Colors.white, 0.45)!,
            color.withOpacity(0.70),
            color.withOpacity(0.25),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.18),
            blurRadius: 14,
            offset: const Offset(4, 6),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/clay_card.dart';
import '../utils/storage.dart';

class ScoresScreen extends StatefulWidget {
  const ScoresScreen({super.key});

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen>
    with SingleTickerProviderStateMixin {

  late final AnimationController _ctrl;
  List<ScoreEntry> _scores = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _load();
  }

  Future<void> _load() async {
    final scores = await AppStorage.getScores();
    if (!mounted) return;
    setState(() {
      _scores = scores;
      _loading = false;
    });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Staggered interval for item i
  Animation<double> _slideAnim(int i) {
    final start = (i * 0.08).clamp(0.0, 0.7);
    final end   = (start + 0.4).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _ctrl,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── App bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  _BackBtn(),
                  const SizedBox(width: 14),
                  Text('Scores', style: AppTextStyles.displaySmall),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── List ──
            Expanded(
              child: _loading
                  ? const SizedBox()
                  : _scores.isEmpty
                      ? _buildEmpty()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: _scores.length,
                          itemBuilder: (_, i) {
                            return AnimatedBuilder(
                              animation: _slideAnim(i),
                              builder: (_, child) {
                                final t = _slideAnim(i).value;
                                return Opacity(
                                  opacity: t,
                                  child: Transform.translate(
                                    offset: Offset(0, 24 * (1 - t)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _ScoreCard(
                                rank: i + 1,
                                entry: _scores[i],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sports_esports_rounded,
              size: 56, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text('No scores yet!', style: AppTextStyles.bodyLarge),
          const SizedBox(height: 4),
          Text('Play a game to get on the board.',
              style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

// ── Score card ──────────────────────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.rank, required this.entry});
  final int rank;
  final ScoreEntry entry;

  String get _formattedDate {
    final d = entry.date;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClayCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            // Rank
            SizedBox(
              width: 36,
              child: Text(
                '#$rank',
                style: AppTextStyles.scoreRank,
              ),
            ),
            const SizedBox(width: 12),

            // Score
            Expanded(
              child: Text(
                '${entry.score} pts',
                style: AppTextStyles.scoreValue,
              ),
            ),

            // Date
            Text(_formattedDate, style: AppTextStyles.scoreDate),
          ],
        ),
      ),
    );
  }
}

// ── Back button ─────────────────────────────────────────────────────────────

class _BackBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: AppColors.neumorphicShadows,
        ),
        child: const Icon(Icons.arrow_back_ios_new_rounded,
            size: 18, color: AppColors.textPrimary),
      ),
    );
  }
}

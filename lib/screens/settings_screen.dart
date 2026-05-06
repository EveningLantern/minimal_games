import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/clay_card.dart';
import '../utils/storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sound    = true;
  bool _haptics  = true;
  String _speed  = 'normal'; // 'slow' | 'normal' | 'fast'
  bool _loading  = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await AppStorage.getSoundEnabled();
    final h = await AppStorage.getHapticsEnabled();
    final sp = await AppStorage.getBallSpeed();
    if (!mounted) return;
    setState(() {
      _sound   = s;
      _haptics = h;
      _speed   = sp;
      _loading = false;
    });
  }

  Future<void> _setSound(bool v) async {
    HapticFeedback.selectionClick();
    setState(() => _sound = v);
    await AppStorage.setSoundEnabled(v);
  }

  Future<void> _setHaptics(bool v) async {
    HapticFeedback.selectionClick();
    setState(() => _haptics = v);
    await AppStorage.setHapticsEnabled(v);
  }

  Future<void> _setSpeed(String v) async {
    HapticFeedback.selectionClick();
    setState(() => _speed = v);
    await AppStorage.setBallSpeed(v);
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
                  Text('Settings', style: AppTextStyles.displaySmall),
                ],
              ),
            ),

            const SizedBox(height: 28),

            if (!_loading) ...[
              // ── Toggle rows ──
              _ToggleRow(
                label: 'Sound FX',
                icon: Icons.volume_up_rounded,
                value: _sound,
                onChanged: _setSound,
              ),
              _ToggleRow(
                label: 'Haptics',
                icon: Icons.vibration_rounded,
                value: _haptics,
                onChanged: _setHaptics,
              ),

              const SizedBox(height: 24),

              // ── Speed segment ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.speed_rounded,
                              color: AppColors.accentSand, size: 20),
                          const SizedBox(width: 10),
                          Text('Ball Speed',
                              style: AppTextStyles.settingsLabel),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SpeedSegment(
                        selected: _speed,
                        onSelect: _setSpeed,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Toggle row ──────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ClayCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accentPink, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: AppTextStyles.settingsLabel),
            ),
            _NeuToggle(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

// ── Neumorphic toggle ────────────────────────────────────────────────────────

class _NeuToggle extends StatelessWidget {
  const _NeuToggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const w = 52.0;
    const h = 28.0;
    const thumbR = 11.0;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: w, height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h / 2),
          color: value
              ? AppColors.accentPink.withOpacity(0.30)
              : AppColors.surface,
          boxShadow: value
              ? AppColors.neumorphicPressedShadows
              : AppColors.neumorphicShadows,
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  width: thumbR * 2,
                  height: thumbR * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.35),
                      radius: 0.85,
                      colors: [
                        Colors.white,
                        value
                            ? AppColors.accentPink
                            : AppColors.surface,
                      ],
                    ),
                    boxShadow: AppColors.neumorphicShadows,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Speed segmented control ──────────────────────────────────────────────────

class _SpeedSegment extends StatelessWidget {
  const _SpeedSegment({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  static const _options = ['slow', 'normal', 'fast'];
  static const _labels  = ['Slow', 'Normal', 'Fast'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_options.length, (i) {
        final isSelected = _options[i] == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(_options[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                left: i == 0 ? 0 : 6,
                right: i == _options.length - 1 ? 0 : 6,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isSelected
                    ? AppColors.accentSand.withOpacity(0.35)
                    : Colors.transparent,
                boxShadow: isSelected
                    ? AppColors.neumorphicPressedShadows
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                _labels[i],
                style: AppTextStyles.settingsSegment.copyWith(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── Reusable back button ──────────────────────────────────────────────────────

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

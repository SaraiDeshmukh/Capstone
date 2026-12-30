import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/ds.dart';
import '../theme/levels.dart';
import 'picture.dart';

/// The celebration when a child moves up a level.
class LevelUpScreen extends StatefulWidget {
  final String newLevel;
  final VoidCallback onContinue;

  const LevelUpScreen({
    super.key,
    required this.newLevel,
    required this.onContinue,
  });

  @override
  State<LevelUpScreen> createState() => _LevelUpScreenState();
}

class _LevelUpScreenState extends State<LevelUpScreen>
    with TickerProviderStateMixin {
  // Trophy entrance — elastic bounce
  late AnimationController _trophyCtrl;
  late Animation<double> _trophyScale;

  // Glow rings — continuous pulse
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  // Sparkle burst — one-shot outward
  late AnimationController _burstCtrl;

  // Text + subtitle slide-up
  late AnimationController _textCtrl;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  // Level badge — elastic bounce
  late AnimationController _badgeCtrl;
  late Animation<double> _badgeScale;

  // Button final fade-in
  late AnimationController _btnCtrl;
  late Animation<double> _btnFade;

  @override
  void initState() {
    super.initState();

    _trophyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _trophyScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _trophyCtrl, curve: Curves.elasticOut));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(
      begin: 0.25,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _textFade = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut);
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));

    _badgeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _badgeScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _badgeCtrl, curve: Curves.elasticOut));

    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _btnFade = CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut);

    // Stagger the sequence
    _trophyCtrl.forward();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _burstCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _textCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) _badgeCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _btnCtrl.forward();
    });
  }

  @override
  void dispose() {
    _trophyCtrl.dispose();
    _glowCtrl.dispose();
    _burstCtrl.dispose();
    _textCtrl.dispose();
    _badgeCtrl.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = levelColor(widget.newLevel);
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Lottie.asset(
                'assets/confetti.json',
                repeat: false,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: PageWidth(
                max: 460,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 210,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _burstCtrl,
                            builder:
                                (_, __) => CustomPaint(
                                  size: const Size.square(210),
                                  painter: _SparklePainter(
                                    progress: Curves.easeOut.transform(
                                      _burstCtrl.value,
                                    ),
                                    color: color,
                                  ),
                                ),
                          ),
                          AnimatedBuilder(
                            animation: _glowAnim,
                            builder:
                                (_, __) => Container(
                                  width: 140 + _glowAnim.value * 22,
                                  height: 140 + _glowAnim.value * 22,
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(
                                      0.35 * _glowAnim.value,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                          ),
                          ScaleTransition(
                            scale: _trophyScale,
                            child: Container(
                              width: 128,
                              height: 128,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                boxShadow: AppShadows.pop,
                                border: Border.all(
                                  color: AppColors.ink,
                                  width: 3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Picture('trophy', size: 86),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textFade,
                        child: Column(
                          children: [
                            Text('Level up!', style: AppText.head(40)),
                            const SizedBox(height: 6),
                            Text(
                              'Your reading is growing and growing!',
                              textAlign: TextAlign.center,
                              style: AppText.body(19, w: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ScaleTransition(
                      scale: _badgeScale,
                      child: AppCard(
                        color: color,
                        child: Column(
                          children: [
                            Text(
                              'You are now on',
                              style: AppText.body(18, w: FontWeight.w700),
                            ),
                            Text(
                              levelName(widget.newLevel),
                              style: AppText.head(52),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeTransition(
                      opacity: _btnFade,
                      child: AppButton(
                        'Keep going!',
                        big: true,
                        icon: Icons.arrow_forward_rounded,
                        onTap: widget.onContinue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sparkle burst painter ────────────────────────────────────────────────────

class _SparklePainter extends CustomPainter {
  final double progress; // 0 → 1
  final Color color;

  const _SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2 * 0.88;
    final paint = Paint()..style = PaintingStyle.fill;

    // 14 dots at different angles, alternating 3 sizes and 3 colors
    const count = 14;
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * pi - pi / 2;
      final sizeFactor = i % 3 == 0 ? 7.0 : (i % 3 == 1 ? 5.0 : 3.5);
      final dist = maxR * progress;
      final opacity = ((1.0 - progress) * (i % 2 == 0 ? 0.95 : 0.65)).clamp(
        0.0,
        1.0,
      );

      final dotColor =
          i % 3 == 0 ? color : (i % 3 == 1 ? AppColors.sun : AppColors.salmon);
      paint.color = dotColor.withOpacity(opacity);

      canvas.drawCircle(
        Offset(center.dx + cos(angle) * dist, center.dy + sin(angle) * dist),
        sizeFactor,
        paint,
      );
    }

    // Extra 6 tiny star-points for depth
    for (int i = 0; i < 6; i++) {
      final angle = (i / 6) * 2 * pi;
      final dist = maxR * progress * 0.6;
      final opacity = ((1.0 - progress) * 0.5).clamp(0.0, 1.0);
      paint.color = AppColors.sun.withOpacity(opacity);
      canvas.drawCircle(
        Offset(center.dx + cos(angle) * dist, center.dy + sin(angle) * dist),
        3.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.progress != progress;
}

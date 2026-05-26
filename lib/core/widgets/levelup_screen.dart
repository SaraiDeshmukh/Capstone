import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/ds.dart';

/// Shared animated level-up screen used by all activities.
///
/// Usage:
///   if (_showLevelUp) return LevelUpScreen(
///     newLevel: _currentLevel,
///     color: AppColors.gold,
///     message: "You're a Verb Hero! 🌟",
///     onContinue: _levelUp,
///   );
class LevelUpScreen extends StatefulWidget {
  final String newLevel;
  final Color color;
  final String message;
  final VoidCallback onContinue;

  const LevelUpScreen({
    super.key,
    required this.newLevel,
    required this.color,
    required this.message,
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
        vsync: this, duration: const Duration(milliseconds: 750));
    _trophyScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _trophyCtrl, curve: Curves.elasticOut));

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.25, end: 1.0).animate(
        CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _burstCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _textFade =
        CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut);
    _textSlide =
        Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
            .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));

    _badgeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _badgeScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _badgeCtrl, curve: Curves.elasticOut));

    _btnCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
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
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Confetti overlay ────────────────────────────────────────
            Positioned.fill(
              child: IgnorePointer(
                child: Lottie.asset(
                  'assets/confetti.json',
                  repeat: false,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // ── Content ─────────────────────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Trophy + sparkle ring ──────────────────────────────
                  SizedBox(
                    width: 210,
                    height: 210,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Burst sparkles
                        AnimatedBuilder(
                          animation: _burstCtrl,
                          builder: (_, __) => CustomPaint(
                            size: const Size(210, 210),
                            painter: _SparklePainter(
                              progress: Curves.easeOut
                                  .transform(_burstCtrl.value),
                              color: widget.color,
                            ),
                          ),
                        ),
                        // Outer glow ring — pulses
                        AnimatedBuilder(
                          animation: _glowAnim,
                          builder: (_, __) => Container(
                            width: 140 + _glowAnim.value * 22,
                            height: 140 + _glowAnim.value * 22,
                            decoration: BoxDecoration(
                              color: widget.color
                                  .withOpacity(0.12 * _glowAnim.value),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        // Inner glow ring
                        AnimatedBuilder(
                          animation: _glowAnim,
                          builder: (_, __) => Container(
                            width: 118,
                            height: 118,
                            decoration: BoxDecoration(
                              color: widget.color.withOpacity(
                                  0.10 + _glowAnim.value * 0.10),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        // Trophy circle — elastic bounce entrance
                        ScaleTransition(
                          scale: _trophyScale,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  widget.color.withOpacity(0.85),
                                  widget.color,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: AppShadows.glow(widget.color),
                              border: Border.all(
                                  color: AppColors.ink, width: 2.5),
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Heading + message — slide up ───────────────────────
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(children: [
                        Text('Level Up!', style: AppText.head(38)),
                        const SizedBox(height: 8),
                        Text(
                          widget.message,
                          style: AppText.body(16,
                              color: AppColors.inkSub, height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Level badge — elastic bounce ───────────────────────
                  ScaleTransition(
                    scale: _badgeScale,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 26),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            widget.color.withOpacity(0.10),
                            widget.color.withOpacity(0.20),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                            color: widget.color.withOpacity(0.40),
                            width: 2.0),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(children: [
                        Text('New Level',
                            style: AppText.body(14,
                                color: AppColors.inkSub)),
                        const SizedBox(height: 6),
                        Text(
                          widget.newLevel,
                          style: AppText.head(60, color: widget.color),
                        ),
                        const SizedBox(height: 4),
                        const Text('🎉', style: TextStyle(fontSize: 26)),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Continue button — fades in last ────────────────────
                  FadeTransition(
                    opacity: _btnFade,
                    child: AppPrimaryBtn(
                      label: 'Keep Going!',
                      icon: Icons.arrow_forward_rounded,
                      color: widget.color,
                      onTap: widget.onContinue,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      final opacity = ((1.0 - progress) * (i % 2 == 0 ? 0.95 : 0.65))
          .clamp(0.0, 1.0);

      final dotColor = i % 3 == 0
          ? color
          : (i % 3 == 1 ? AppColors.sun : AppColors.berry);
      paint.color = dotColor.withOpacity(opacity);

      canvas.drawCircle(
        Offset(center.dx + cos(angle) * dist,
            center.dy + sin(angle) * dist),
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
        Offset(center.dx + cos(angle) * dist,
            center.dy + sin(angle) * dist),
        3.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.progress != progress;
}

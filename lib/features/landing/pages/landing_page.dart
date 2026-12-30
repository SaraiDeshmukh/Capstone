import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../core/utils/links.dart';
import '../../../core/widgets/flo.dart';

/// The first page, for people who are not signed in.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBg,
    body: DotGridBackground(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 900;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Stack(
                children: [
                  // Behind everything, so no colour shows through the buttons.
                  const Positioned.fill(child: IgnorePointer(child: _Bobs())),
                  SafeArea(
                    child: PageWidth(
                      max: 1080,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _TopBar(),
                            SizedBox(height: wide ? 56 : 28),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 660,
                                ),
                                child: _Hero(big: wide),
                              ),
                            ),
                            const SizedBox(height: 56),
                            Text(
                              'Made with care for every kind of reader.\n'
                              '© ReadFlow',
                              textAlign: TextAlign.center,
                              style: AppText.body(16, color: AppColors.inkSub),
                            ),
                            const SizedBox(height: 28),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: LayoutBuilder(
      builder:
          (_, box) => Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: const ExcludeSemantics(
                  child: Flo(size: 30, eyes: FloEyes.reading),
                ),
              ),
              const SizedBox(width: 10),
              Text('ReadFlow', style: AppText.head(25)),
              const Spacer(),
              if (box.maxWidth > 560) ...[
                const AppTag('Dyslexia-friendly', color: AppColors.surface),
                const SizedBox(width: 14),
              ],
              AppButton.outline(
                'Sign in',
                expand: false,
                onTap: () => Navigator.pushNamed(context, '/signin'),
              ),
            ],
          ),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.big});
  final bool big;

  @override
  Widget build(BuildContext context) {
    final size = big ? 62.0 : 44.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Step by step,',
                style: AppText.head(size, w: FontWeight.w800),
              ),
              DecoratedBox(
                // The yellow pen stroke sits behind the words.
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.74, 0.74, 0.92, 0.92],
                    colors: [
                      Colors.transparent,
                      AppColors.sun,
                      AppColors.sun,
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text(
                  'word by word.',
                  style: AppText.head(
                    size,
                    color: AppColors.primary,
                    w: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'ReadFlow listens as you read aloud, gives gentle feedback, and '
          'turns practice into play. Built for kids who learn differently.',
          style: AppText.body(big ? 20 : 18, height: 1.5),
        ),
        const SizedBox(height: 26),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            children: [
              AppButton(
                "Get started, it's free",
                big: true,
                icon: Icons.arrow_forward_rounded,
                onTap: () => Navigator.pushNamed(context, '/signin'),
              ),
              const SizedBox(height: 10),
              AppButton.outline(
                'Try a reading game',
                icon: Icons.sports_esports_rounded,
                onTap: () => Navigator.pushNamed(context, '/signin'),
              ),
              const SizedBox(height: 10),
              AppButton.outline(
                'How it works',
                icon: Icons.lightbulb_outline_rounded,
                onTap: () => openLink(howItWorksUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.verified_outlined,
              size: 24,
              color: AppColors.inkSub,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Backed by research and matched to the CEFR, the European scale '
                'for language levels.',
                style: AppText.body(16, color: AppColors.inkSub),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Soft circles that bob up and down behind the words and buttons.
class _Bobs extends StatefulWidget {
  const _Bobs();

  @override
  State<_Bobs> createState() => _BobsState();
}

class _BobsState extends State<_Bobs> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // They stay still for anyone who asked the device for less movement.
    if (MediaQuery.of(context).disableAnimations) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: CustomPaint(painter: _BobsPainter(_time)));
}

class _BobsPainter extends CustomPainter {
  _BobsPainter(this.time) : super(repaint: time);
  final Animation<double> time;

  /// Where each circle is (as a part of the page), its size and colour.
  static const _circles = [
    (0.96, 0.05, 150.0, AppColors.sun),
    (0.03, 0.14, 74.0, AppColors.salmon),
    (0.80, 0.24, 46.0, AppColors.leaf),
    (0.10, 0.36, 40.0, AppColors.sky),
    (0.97, 0.43, 96.0, AppColors.lilac),
    (0.02, 0.57, 130.0, AppColors.leaf),
    (0.72, 0.63, 58.0, AppColors.orange),
    (0.20, 0.74, 64.0, AppColors.sun),
    (0.95, 0.80, 120.0, AppColors.sky),
    (0.06, 0.93, 90.0, AppColors.lilac),
    (0.55, 0.96, 44.0, AppColors.salmon),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final scale = (size.width / 900).clamp(0.65, 1.0);
    for (final (i, (x, y, across, color)) in _circles.indexed) {
      // Each one starts somewhere else in its bob, and some go round twice.
      final a = 2 * pi * (time.value * (i.isEven ? 1 : 2) + i * 0.29);
      canvas.drawCircle(
        Offset(x * size.width + cos(a) * 6, y * size.height + sin(a) * 16),
        across * scale / 2,
        Paint()..color = color.withOpacity(0.28),
      );
    }
  }

  @override
  bool shouldRepaint(_BobsPainter old) => false;
}

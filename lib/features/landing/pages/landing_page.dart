import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../core/utils/links.dart';
import '../../../core/widgets/flo.dart';
import '../../../core/widgets/picture.dart';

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
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _CirclesPainter()),
                    ),
                  ),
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
                            if (wide)
                              const Row(
                                children: [
                                  Expanded(flex: 6, child: _Hero(big: true)),
                                  SizedBox(width: 48),
                                  Expanded(flex: 5, child: _PictureCards()),
                                ],
                              )
                            else ...[
                              const _Hero(big: false),
                              const SizedBox(height: 40),
                              const _PictureCards(),
                            ],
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

/// Four cards that show what children do here.
class _PictureCards extends StatelessWidget {
  const _PictureCards();

  static const _cards = [
    ('act_read', 'Read out loud', AppColors.sky, -0.03),
    ('act_story', 'Solve tiny stories', AppColors.leaf, 0.025),
    ('act_jumble', 'Play word games', AppColors.lilac, 0.02),
    ('badge_trophy', 'Win badges', AppColors.sun, -0.025),
  ];

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: LayoutBuilder(
        builder: (_, box) {
          final width = (box.maxWidth - 18) / 2;
          return Wrap(
            spacing: 18,
            runSpacing: 14,
            children: [
              for (final (picture, text, color, turn) in _cards)
                Transform.rotate(
                  angle: turn,
                  child: PopBox(
                    width: width,
                    color: color,
                    depth: 6,
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.ink, width: 2),
                          ),
                          child: Picture(picture, size: 74),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          style: AppText.head(18),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// Three quiet circles.
class _CirclesPainter extends CustomPainter {
  const _CirclesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void circle(double x, double y, double r, Color color) => canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()..color = color.withOpacity(0.22),
    );
    final r = min(size.width, 900.0);
    canvas.clipRect(Offset.zero & size);
    circle(size.width, 40, r * 0.24, AppColors.sun);
    circle(0, size.height * 0.52, r * 0.18, AppColors.leaf);
    circle(size.width, size.height * 0.94, r * 0.2, AppColors.sky);
  }

  @override
  bool shouldRepaint(_CirclesPainter old) => false;
}

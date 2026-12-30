import 'dart:math';

import 'package:flutter/material.dart';

/// A crayon hand that waves hello when the page opens, and again now and then.
/// While it waves it flips between three drawings, like a hand-drawn cartoon.
class WavingHand extends StatefulWidget {
  const WavingHand({super.key, this.size = 104});
  final double size;

  @override
  State<WavingHand> createState() => _WavingHandState();
}

class _WavingHandState extends State<WavingHand>
    with SingleTickerProviderStateMixin {
  static const _drawings = [
    AssetImage('assets/pictures/hand_1.webp'),
    AssetImage('assets/pictures/hand_2.webp'),
    AssetImage('assets/pictures/hand_3.webp'),
  ];
  static const _marks = AssetImage('assets/pictures/hand_marks.webp');

  /// One wave and the rest after it, in seconds.
  static const _wave = 2.6;
  static const _all = 4.4;

  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_all * 1000).round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final drawing in _drawings) {
      precacheImage(drawing, context);
    }
    // Some people get dizzy from things that move, and tell their device so.
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock
        ..stop()
        ..value = 1;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: AnimatedBuilder(
      animation: _clock,
      builder: (_, __) {
        final time = _clock.value * _all;
        final waving = time < _wave;
        // Starts and ends gently, with the big swings in the middle.
        final power = waving ? sin(pi * time / _wave) : 0.0;
        final swing = sin(time * 2 * pi * 1.9) * power;
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // The little lines are around the hand, so they stick out a bit.
            Opacity(
              opacity: power,
              child: Transform.scale(scale: 1.25, child: _image(_marks)),
            ),
            Transform.rotate(
              angle: 0.04 + 0.3 * swing,
              // Turns at the wrist.
              alignment: const Alignment(0.04, 0.7),
              child: _image(_drawings[waving ? (time * 8).floor() % 3 : 0]),
            ),
          ],
        );
      },
    ),
  );

  Widget _image(ImageProvider image) => Image(
    image: image,
    fit: BoxFit.contain,
    gaplessPlayback: true,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

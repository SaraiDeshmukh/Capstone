import 'package:flutter/material.dart';

import '../theme/ds.dart';

enum FloEyes { reading, open, happy }

/// Flo, the ReadFlow reading buddy, drawn in code so there is nothing to
/// download and every part can move later.
class Flo extends StatelessWidget {
  const Flo({super.key, this.size = 160, this.eyes = FloEyes.happy});

  /// The height. Flo is a little wider than she is tall.
  final double size;
  final FloEyes eyes;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * 900 / 700, size),
    painter: FloPainter(eyes: eyes),
  );
}

class FloPainter extends CustomPainter {
  const FloPainter({
    this.eyes = FloEyes.happy,
    this.nod = 0,
    this.rightHand = true,
  });
  final FloEyes eyes;

  /// How far her head is lifted, from 0 to 1.
  final double nod;

  /// Left out when her arm is drawn somewhere else.
  final bool rightHand;

  static const _ink = Color(0xFF32312F);
  static const _skin = Color(0xFFFFDFCB);
  static const _book = Color(0xFFC5E2F6);
  static const _mat = Color(0xFFFFED95);

  @override
  void paint(Canvas canvas, Size size) {
    // The drawing uses the logo's own grid: x 90 to 990, y 90 to 790.
    canvas.scale(size.width / 900, size.height / 700);
    canvas.translate(-90, -90);

    final line =
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    void shape(Path path, Color fill) {
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, line);
    }

    // Reading mat
    shape(
      Path()
        ..moveTo(293, 612)
        ..lineTo(787, 612)
        ..lineTo(881, 759)
        ..lineTo(200, 759)
        ..close(),
      _mat,
    );
    // Head
    canvas.save();
    canvas.translate(0, -20 * nod);
    shape(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(540, 363), radius: 152)),
      _skin,
    );
    // Hair
    canvas.drawPath(
      Path()
        ..moveTo(546, 208)
        ..quadraticBezierTo(526, 190, 528, 158),
      line,
    );
    _eyes(canvas, line);
    canvas.restore();
    // Book
    shape(
      Path()
        ..moveTo(293, 355)
        ..lineTo(509, 430)
        ..lineTo(509, 612)
        ..lineTo(293, 612)
        ..close(),
      _book,
    );
    shape(
      Path()
        ..moveTo(787, 355)
        ..lineTo(572, 430)
        ..lineTo(572, 612)
        ..lineTo(787, 612)
        ..close(),
      _book,
    );
    shape(Path()..addRect(const Rect.fromLTRB(509, 430, 572, 612)), _book);
    // Hands
    for (final x in [292.0, if (rightHand) 788.0]) {
      shape(
        Path()..addOval(
          Rect.fromCenter(center: Offset(x, 494), width: 78, height: 90),
        ),
        _skin,
      );
    }
  }

  void _eyes(Canvas canvas, Paint line) {
    for (final x in const [480.0, 600.0]) {
      switch (eyes) {
        case FloEyes.reading:
          canvas.drawPath(
            Path()
              ..moveTo(x - 25, 360)
              ..quadraticBezierTo(x, 380, x + 25, 360),
            line,
          );
        case FloEyes.happy:
          canvas.drawPath(
            Path()
              ..moveTo(x - 27, 368)
              ..quadraticBezierTo(x, 334, x + 27, 368),
            line,
          );
        case FloEyes.open:
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, 352), width: 34, height: 48),
            Paint()..color = _ink,
          );
          canvas.drawCircle(
            Offset(x + 6, 343),
            7,
            Paint()..color = Colors.white,
          );
      }
    }
  }

  @override
  bool shouldRepaint(FloPainter old) =>
      old.eyes != eyes || old.nod != nod || old.rightHand != rightHand;
}

/// Flo with a speech bubble beside her (or above her on a narrow screen).
class FloSays extends StatelessWidget {
  const FloSays({
    super.key,
    required this.child,
    this.eyes = FloEyes.happy,
    this.floHeight = 130,
    this.color = AppColors.surface,
  });
  final Widget child;
  final FloEyes eyes;
  final double floHeight;
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final flo = ExcludeSemantics(child: Flo(size: floHeight, eyes: eyes));
      if (box.maxWidth < 520) {
        return Column(
          children: [
            _Bubble(tail: _Tail.bottom, color: color, child: child),
            const SizedBox(height: 2),
            flo,
          ],
        );
      }
      return Row(
        children: [
          flo,
          const SizedBox(width: 4),
          Expanded(
            child: _Bubble(tail: _Tail.left, color: color, child: child),
          ),
        ],
      );
    },
  );
}

enum _Tail { left, bottom }

class _Bubble extends StatelessWidget {
  const _Bubble({required this.child, required this.tail, required this.color});
  final Widget child;
  final _Tail tail;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(tail, color),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        tail == _Tail.left ? 38 : 20,
        18,
        20,
        tail == _Tail.bottom ? 36 : 18,
      ),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.tail, this.color);
  final _Tail tail;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const t = 18.0;
    final left = tail == _Tail.left;
    final box =
        left
            ? Rect.fromLTRB(t, 1, size.width - 1, size.height - 1)
            : Rect.fromLTRB(1, 1, size.width - 1, size.height - t);
    final bubble =
        Path()
          ..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(24)));
    final mid = left ? size.height / 2 : size.width / 2;
    final point = Path();
    if (left) {
      point
        ..moveTo(t + 4, mid - 13)
        ..lineTo(0, mid + 6)
        ..lineTo(t + 4, mid + 13)
        ..close();
    } else {
      point
        ..moveTo(mid - 14, size.height - t - 4)
        ..lineTo(mid, size.height - 1)
        ..lineTo(mid + 14, size.height - t - 4)
        ..close();
    }
    final all = Path.combine(PathOperation.union, bubble, point);
    canvas.drawPath(all, Paint()..color = color);
    canvas.drawPath(
      all,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.color != color || old.tail != tail;
}

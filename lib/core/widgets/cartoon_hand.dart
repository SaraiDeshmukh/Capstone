import 'package:flutter/material.dart';

/// A cartoon hand saying hello, drawn to match Flo.
class CartoonHand extends StatelessWidget {
  const CartoonHand({super.key, this.size = 92, this.turn = 0.12});
  final double size;

  /// How far the hand leans, in radians, from the wrist.
  final double turn;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _HandPainter(turn));
}

class _HandPainter extends CustomPainter {
  const _HandPainter(this.turn);
  final double turn;

  static const _ink = Color(0xFF32312F);
  static const _skin = Color(0xFFFFDFCB);
  static const _cuff = Color(0xFFC5E2F6);

  // Palm, four fingers and thumb: start x, start y, end x, end y, width.
  static const _parts = [
    [-2.0, -34.0, -2.0, -74.0, 84.0],
    [-33.0, -88.0, -60.0, -156.0, 28.0],
    [-11.0, -100.0, -21.0, -181.0, 29.0],
    [17.0, -98.0, 27.0, -175.0, 29.0],
    [40.0, -82.0, 68.0, -141.0, 26.0],
    [-32.0, -38.0, -97.0, -84.0, 29.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 276;
    canvas.scale(s, s);
    canvas.translate(138, 212);
    // Lean from the wrist, like a real wave.
    canvas.translate(0, 34);
    canvas.rotate(turn);
    canvas.translate(0, -34);

    void lines(double extra, Color color) {
      for (final p in _parts) {
        canvas.drawLine(
          Offset(p[0], p[1]),
          Offset(p[2], p[3]),
          Paint()
            ..color = color
            ..strokeCap = StrokeCap.round
            ..strokeWidth = p[4] + extra,
        );
      }
    }

    lines(26, _ink);
    lines(0, _skin);
    final cuff = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-52, 6, 104, 44),
      const Radius.circular(14),
    );
    canvas.drawRRect(cuff, Paint()..color = _cuff);
    canvas.drawRRect(
      cuff,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13,
    );
  }

  @override
  bool shouldRepaint(_HandPainter old) => old.turn != turn;
}

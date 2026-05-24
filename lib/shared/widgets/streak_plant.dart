import 'dart:math';
import 'package:flutter/material.dart';

/// An illustrated plant that grows a new leaf for each consecutive day of
/// reading practice.
///
/// [streak]  – number of consecutive days active (0 = no activity yet).
/// [isAlive] – false when the user missed a day; plant goes grey & wilted.
class StreakPlant extends StatelessWidget {
  final int  streak;
  final bool isAlive;

  const StreakPlant({
    super.key,
    required this.streak,
    required this.isAlive,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(80, 108),
      painter: _PlantPainter(streak: streak, isAlive: isAlive),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PlantPainter extends CustomPainter {
  final int  streak;
  final bool isAlive;

  const _PlantPainter({required this.streak, required this.isAlive});

  // ── Colour palette ──────────────────────────────────────────────────────────
  static const _potBody  = Color(0xFFD4754E);
  static const _potRim   = Color(0xFFBF5E38);
  static const _soil     = Color(0xFF6D4C41);
  static const _stemGreen  = Color(0xFF388E3C);
  static const _leafFill   = Color(0xFF66BB6A);
  static const _leafVein   = Color(0xFF2E7D32);
  static const _deadStem   = Color(0xFFAAAAAA);
  static const _deadLeaf   = Color(0xFFCCCCCC);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stemC  = isAlive ? _stemGreen : _deadStem;
    final leafC  = isAlive ? _leafFill  : _deadLeaf;
    final veinC  = isAlive ? _leafVein  : _deadStem;

    _drawPot(canvas, w, h);

    final stemBottom = h * 0.700;
    final stemH      = _stemHeight(h);
    final stemTop    = stemBottom - stemH;
    final cx         = w / 2;

    _drawStem(canvas, cx, stemBottom, stemTop, stemC);

    if (streak > 0) {
      _drawLeaves(canvas, cx, stemBottom, stemTop, leafC, veinC);
      _drawBud(canvas, cx, stemTop, leafC, veinC);
    }
  }

  // ── Pot ────────────────────────────────────────────────────────────────────
  void _drawPot(Canvas canvas, double w, double h) {
    final potTop = h * 0.71;
    final potH   = h - potTop;

    // Rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, potTop - 5, w * 0.88, 11),
        const Radius.circular(5),
      ),
      Paint()..color = _potRim,
    );

    // Body (slightly tapered bottom via rounded corners)
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.12, potTop + 2, w * 0.76, potH - 4),
        topLeft:     const Radius.circular(4),
        topRight:    const Radius.circular(4),
        bottomLeft:  const Radius.circular(10),
        bottomRight: const Radius.circular(10),
      ),
      Paint()..color = _potBody,
    );

    // Soil strip
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.12, potTop + 2, w * 0.76, 12),
        topLeft:  const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      Paint()..color = _soil,
    );

    // Subtle highlight on pot face
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, potTop + 8, w * 0.08, potH * 0.55),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withOpacity(0.13),
    );
  }

  // ── Stem ───────────────────────────────────────────────────────────────────
  double _stemHeight(double h) {
    if (streak == 0) return h * 0.18;
    final t = (streak.clamp(1, 14) / 14.0);
    return h * (0.20 + 0.44 * t);
  }

  void _drawStem(Canvas canvas, double cx, double bottom, double top, Color c) {
    final paint = Paint()
      ..color = c
      ..strokeWidth = 3.4
      ..strokeCap   = StrokeCap.round
      ..style       = PaintingStyle.stroke;

    if (!isAlive) {
      // Wilted — gentle droop to the right
      final path = Path()
        ..moveTo(cx, bottom)
        ..quadraticBezierTo(
          cx + 14, bottom - (bottom - top) * 0.5,
          cx + 20, top,
        );
      canvas.drawPath(path, paint);
    } else {
      canvas.drawLine(Offset(cx, bottom), Offset(cx, top), paint);
    }
  }

  // ── Leaves ─────────────────────────────────────────────────────────────────
  /// One leaf per day of streak, up to 8. Leaves alternate left/right.
  void _drawLeaves(Canvas canvas, double cx, double stemBottom,
      double stemTop, Color fill, Color vein) {
    final totalH = stemBottom - stemTop;
    final count  = streak.clamp(1, 8);

    // [heightFraction, side: -1=left +1=right, baseSize]
    final defs = <List<double>>[
      [0.18, -1, 13],
      [0.34,  1, 15],
      [0.49, -1, 16],
      [0.62,  1, 16],
      [0.73, -1, 14],
      [0.82,  1, 13],
      [0.88, -1, 11],
      [0.93,  1, 11],
    ];

    for (int i = 0; i < count && i < defs.length; i++) {
      final d  = defs[i];
      final y  = stemBottom - totalH * d[0];
      _drawLeaf(canvas, Offset(cx, y), d[1], d[2], fill, vein);
    }
  }

  void _drawLeaf(Canvas canvas, Offset base, double side, double size,
      Color fill, Color vein) {
    const angle = 38.0 * pi / 180;
    final dx  = side * cos(angle) * size;
    final dy  = -sin(angle) * size;
    final tip = Offset(base.dx + dx, base.dy + dy);

    // Bulging control point
    final ctrl = Offset(
      base.dx + dx * 0.52 + side * size * 0.24,
      base.dy + dy * 0.52 - size * 0.04,
    );

    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(
          base.dx + side * size * 0.07,
          base.dy - size * 0.10,
          base.dx, base.dy)
      ..close();

    canvas.drawPath(path, Paint()
      ..color = fill
      ..style = PaintingStyle.fill);

    // Midrib vein
    canvas.drawLine(
      base, tip,
      Paint()
        ..color      = vein
        ..strokeWidth = 1.1
        ..strokeCap  = StrokeCap.round
        ..style      = PaintingStyle.stroke,
    );
  }

  // ── Bud (top of stem) ───────────────────────────────────────────────────────
  void _drawBud(Canvas canvas, double cx, double stemTop,
      Color fill, Color dark) {
    final r = streak < 3 ? 5.0 : 6.5;
    canvas.drawCircle(Offset(cx, stemTop - r * 0.7), r,
        Paint()..color = fill);
    canvas.drawCircle(Offset(cx, stemTop - r * 0.7), r * 0.56,
        Paint()..color = dark);
  }

  @override
  bool shouldRepaint(_PlantPainter old) =>
      old.streak != streak || old.isAlive != isAlive;
}

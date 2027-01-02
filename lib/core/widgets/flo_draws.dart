import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/pictures.dart';
import '../services/speaker.dart';
import '../theme/ds.dart';
import 'flo.dart';

/// Flo scribbles a game's crayon picture on a sheet of paper while she says
/// [line]. Saying the line again draws it again.
class FloDraws extends StatefulWidget {
  const FloDraws({
    super.key,
    required this.picture,
    required this.line,
    required this.seconds,
  });
  final String picture;
  final String line;

  /// How long her recording of [line] is at normal speed.
  final double seconds;

  @override
  State<FloDraws> createState() => _FloDrawsState();
}

class _FloDrawsState extends State<FloDraws>
    with SingleTickerProviderStateMixin {
  /// A moment after the last word, for putting the crayon down.
  static const _after = 1.0;

  late final AnimationController _clock = AnimationController(vsync: this);
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (!mounted) return info.dispose();
    final first = _image == null;
    setState(() {
      _image?.dispose();
      _image = info.image;
    });
    if (first) _draw();
  }, onError: (_, __) {});
  ui.Image? _image;

  double get _talking {
    final rate = Speaker.instance.rate.value;
    return widget.seconds /
        (rate < Speaker.normal
            ? 0.85
            : rate > Speaker.normal
            ? 1.15
            : 1);
  }

  void _draw() {
    _clock.duration = Duration(
      milliseconds: ((_talking + _after) * 1000).round(),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else {
      unawaited(_clock.forward(from: 0));
    }
  }

  void _onSaying() {
    if (_image != null && Speaker.instance.saying.value == widget.line) _draw();
  }

  @override
  void initState() {
    super.initState();
    Speaker.instance.saying.addListener(_onSaying);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = pictureFor(widget.picture);
    if (_stream != null || path == null) return;
    _stream = AssetImage(path).resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    Speaker.instance.saying.removeListener(_onSaying);
    _stream?.removeListener(_listener);
    _image?.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: _ScenePainter.size.aspectRatio,
      child: FittedBox(
        child: CustomPaint(
          size: _ScenePainter.size,
          painter: _ScenePainter(_clock, _image, _talking, _after),
        ),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.clock, this.image, this.talking, this.after)
    : super(repaint: clock);
  final Animation<double> clock;
  final ui.Image? image;
  final double talking;
  final double after;

  static const size = Size(330, 178);
  static const _ink = AppColors.ink;
  static const _skin = Color(0xFFFFDFCB);
  static const _crayons = [
    Color(0xFFE2463B),
    Color(0xFF3A8BD6),
    Color(0xFFFCC62B),
    Color(0xFF55B060),
    Color(0xFF8A63CF),
  ];

  // Where Flo sits, how big she is, and where her sheet of paper lies.
  static const _flo = Offset(-4, 62);
  static const _scale = 0.155;
  static const _paper = Offset(244, 86);

  /// A spot of Flo's own drawing, on this scene.
  static Offset _spot(double x, double y) =>
      _flo + Offset(x - 90, y - 90) * _scale;

  /// The way the crayon goes over the 122 x 122 picture.
  static final Path _scribble =
      Path()..addPolygon(const [
        Offset(6, 26),
        Offset(36, 4),
        Offset(6, 58),
        Offset(70, 6),
        Offset(8, 88),
        Offset(100, 10),
        Offset(20, 108),
        Offset(114, 26),
        Offset(50, 114),
        Offset(116, 58),
        Offset(80, 118),
        Offset(116, 92),
      ], false);

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size _) {
    final t = clock.value * (talking + after);
    final drawn = _part(t, 0.25, talking - 0.1);
    final done = t > talking;

    // Flo, her head bobbing while she talks.
    canvas.save();
    canvas.translate(_flo.dx, _flo.dy);
    final bob = !done && t > 0 ? sin(t * 7).abs() : 0.0;
    FloPainter(
      eyes: done ? FloEyes.happy : FloEyes.open,
      nod: bob,
      rightHand: false,
    ).paint(canvas, const Size(900 * _scale, 700 * _scale));
    canvas.restore();

    final jump = sin(pi * _part(t, talking + 0.15, talking + 0.6));
    final tip = _paintPaper(canvas, drawn, jump);
    final colour = _crayons[(drawn * 4.99).floor()];

    // Her hand goes to the paper, draws, and comes back.
    final rest = _spot(790, 494);
    final Offset hand;
    if (t < 0.25) {
      hand = Offset.lerp(rest, tip, Curves.easeInOut.transform(t / 0.25))!;
    } else if (t < talking) {
      hand = tip;
    } else {
      final back = Curves.easeInOut.transform(_part(t, talking, talking + 0.5));
      hand = Offset.lerp(tip, rest, back)!;
    }
    _paintArm(canvas, hand, colour, crayon: t < talking + 0.35);
    _paintSparks(canvas, _part(t, talking + 0.2, talking + 0.8));
  }

  /// The paper with what is on it so far. Returns where the hand has to be.
  Offset _paintPaper(Canvas canvas, double drawn, double jump) {
    canvas.save();
    canvas.translate(_paper.dx, _paper.dy - 10 * jump);
    canvas.rotate((2 + jump * 5) * pi / 180);
    final sheet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-74, -70, 144, 146),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      sheet.shift(const Offset(4, 6)),
      Paint()..color = _ink.withValues(alpha: 0.22),
    );
    canvas.drawRRect(sheet, Paint()..color = const Color(0xFFFFFDF7));
    canvas.drawRRect(
      sheet,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final way = _scribble.computeMetrics().first;
    final picture = image;
    if (picture != null && drawn > 0) {
      const box = Rect.fromLTWH(-63, -58, 122, 122);
      final from = Rect.fromLTWH(
        0,
        0,
        picture.width.toDouble(),
        picture.height.toDouble(),
      );
      final look = Paint()..filterQuality = FilterQuality.medium;
      if (drawn < 1) {
        // Only what the crayon has passed over shows.
        canvas.saveLayer(box, Paint());
        canvas.save();
        canvas.translate(box.left, box.top);
        canvas.drawPath(
          way.extractPath(0, way.length * drawn),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 27
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
        canvas.restore();
        canvas.drawImageRect(
          picture,
          from,
          box,
          look..blendMode = BlendMode.srcIn,
        );
        canvas.restore();
      } else {
        canvas.drawImageRect(picture, from, box, look);
      }
    }
    canvas.restore();

    final at = way.getTangentForOffset(way.length * drawn)!.position;
    return _paper + at + const Offset(-48, -75);
  }

  /// A stretchy arm from her shoulder to the hand.
  void _paintArm(
    Canvas canvas,
    Offset hand,
    Color colour, {
    required bool crayon,
  }) {
    final from = _spot(752, 556);
    final bend = Offset(
      (from.dx + hand.dx) / 2,
      max(from.dy, hand.dy) + min(26, (hand.dx - from.dx).abs() * 0.2),
    );
    final arm =
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, hand.dx, hand.dy);
    Paint stroke(Color c, double width) =>
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    const wide = _scale * 62;
    canvas.drawPath(arm, stroke(_ink, wide + 1));
    canvas.drawPath(arm, stroke(_skin, wide - 4.6));

    canvas.save();
    canvas.translate(hand.dx, hand.dy);
    if (crayon) {
      for (final (path, fill) in [
        (
          Path()..addPolygon(const [
            Offset(-4, 5),
            Offset(-15, 18),
            Offset(-1, 9),
          ], true),
          _ink,
        ),
        (
          Path()..addPolygon(const [
            Offset(-7, 1),
            Offset(3, 10),
            Offset(22, -11),
            Offset(12, -20),
          ], true),
          colour,
        ),
        (
          Path()..addPolygon(const [
            Offset(-7, 1),
            Offset(3, 10),
            Offset(-13, 16),
          ], true),
          colour,
        ),
      ]) {
        canvas.drawPath(path, Paint()..color = fill);
        canvas.drawPath(path, stroke(_ink, 2.4));
      }
    }
    final palm = Rect.fromCenter(
      center: Offset.zero,
      width: 14.8,
      height: 16.4,
    );
    canvas.drawOval(palm, Paint()..color = _skin);
    canvas.drawOval(palm, stroke(_ink, 2.8));
    canvas.restore();
  }

  /// A little burst when the picture is finished.
  void _paintSparks(Canvas canvas, double u) {
    if (u <= 0 || u >= 1) return;
    const angles = [-150, -115, -80, -45, -10];
    for (var i = 0; i < angles.length; i++) {
      final way = Offset.fromDirection(angles[i] * pi / 180);
      final start = const Offset(244, 20) + way * (10 + 34 * u);
      canvas.drawLine(
        start,
        start + way * 9,
        Paint()
          ..color = _crayons[i]
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.image != image || old.talking != talking;
}

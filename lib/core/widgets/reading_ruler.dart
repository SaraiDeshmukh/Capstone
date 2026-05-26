import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../local/dyslexia_settings.dart';
import '../theme/ds.dart';

/// Wraps any widget (typically a Scaffold body) with a draggable reading ruler.
///
/// The ruler is a semi-transparent focus band the user drags up/down to
/// track their position on the page. Everything outside the band is gently
/// dimmed. Enabled only when dyslexia mode AND rulerEnabled are both true.
///
/// Usage — in any activity Scaffold body:
/// ```dart
/// body: ReadingRulerOverlay(child: _activityContent()),
/// ```
class ReadingRulerOverlay extends StatefulWidget {
  const ReadingRulerOverlay({required this.child, super.key});
  final Widget child;

  @override
  State<ReadingRulerOverlay> createState() => _ReadingRulerOverlayState();
}

class _ReadingRulerOverlayState extends State<ReadingRulerOverlay> {
  // Initial ruler position — placed at roughly the first reading line.
  double _rulerTop    = 160.0;
  static const double _rulerHeight = 88.0; // ~3 lines of Lexend 19 px

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DyslexiaSettings>();

    // When ruler is inactive, pass through completely — zero overhead.
    if (!settings.dyslexiaMode || !settings.rulerEnabled) return widget.child;

    final maxTop = MediaQuery.of(context).size.height - _rulerHeight - 80;

    return Stack(
      children: [
        // ── Content (scroll still works — dim regions use IgnorePointer) ────
        widget.child,

        // ── Dim region above ruler ────────────────────────────────────────
        if (_rulerTop > 0)
          Positioned(
            top: 0, left: 0, right: 0,
            height: _rulerTop,
            child: const IgnorePointer(
              child: ColoredBox(color: Color(0x40000000)),
            ),
          ),

        // ── Ruler band (draggable) ────────────────────────────────────────
        Positioned(
          top: _rulerTop, left: 0, right: 0,
          height: _rulerHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: (d) => setState(() {
              _rulerTop = (_rulerTop + d.delta.dy).clamp(0.0, maxTop);
            }),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.teal.withOpacity(0.09),
                border: Border(
                  top:    BorderSide(color: AppColors.teal.withOpacity(0.75), width: 2),
                  bottom: BorderSide(color: AppColors.teal.withOpacity(0.75), width: 2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Drag handle pill
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.drag_indicator_rounded,
                          color: AppColors.teal, size: 16),
                      const SizedBox(width: 4),
                      Text('drag', style: AppText.body(11, color: AppColors.teal)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Dim region below ruler ────────────────────────────────────────
        Positioned(
          top: _rulerTop + _rulerHeight, left: 0, right: 0, bottom: 0,
          child: const IgnorePointer(
            child: ColoredBox(color: Color(0x40000000)),
          ),
        ),
      ],
    );
  }
}

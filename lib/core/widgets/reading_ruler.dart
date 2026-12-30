import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../local/dyslexia_settings.dart';
import '../theme/ds.dart';

/// A bright band that helps a child keep their place. Everything above and
/// below it is a little darker. The band moves when it is dragged, and what is
/// under it can still be tapped.
///
/// Shown only when both "Easier letters" and "Reading ruler" are on.
class ReadingRulerOverlay extends StatefulWidget {
  const ReadingRulerOverlay({required this.child, super.key});
  final Widget child;

  @override
  State<ReadingRulerOverlay> createState() => _ReadingRulerOverlayState();
}

class _ReadingRulerOverlayState extends State<ReadingRulerOverlay> {
  /// Two lines of text.
  static const _height = 88.0;
  static const _handleHeight = 40.0;
  static const _shade = IgnorePointer(
    child: ColoredBox(color: Color(0x40000000), child: SizedBox.expand()),
  );

  double _top = 96;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DyslexiaSettings>();
    if (!settings.dyslexiaMode || !settings.rulerEnabled) return widget.child;

    return LayoutBuilder(
      builder: (_, box) {
        final lowest = (box.maxHeight - _height - _handleHeight).clamp(
          0.0,
          double.infinity,
        );
        final top = _top.clamp(0.0, lowest);
        void drag(DragUpdateDetails d) =>
            setState(() => _top = (top + d.delta.dy).clamp(0.0, lowest));

        return Stack(
          children: [
            widget.child,
            Positioned(top: 0, left: 0, right: 0, height: top, child: _shade),
            Positioned(
              top: top + _height,
              left: 0,
              right: 0,
              bottom: 0,
              child: _shade,
            ),
            Positioned(
              top: top,
              left: 0,
              right: 0,
              height: _height,
              child: GestureDetector(
                // Sees the drag, but lets taps through to the page.
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: drag,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: AppColors.skyDeep,
                          width: 3,
                        ),
                      ),
                    ),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
            // The handle hangs below the band, so it never covers the words.
            Positioned(
              top: top + _height - 3,
              right: 14,
              child: GestureDetector(
                onVerticalDragUpdate: drag,
                child: Container(
                  height: _handleHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: const BoxDecoration(
                    color: AppColors.skyDeep,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(AppRadius.md),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.unfold_more_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Drag',
                        style: AppText.body(
                          16,
                          color: Colors.white,
                          w: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

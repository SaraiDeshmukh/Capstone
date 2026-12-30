import 'package:flutter/material.dart';

import '../../data/pictures.dart';

/// The picture for a word (see lib/data/pictures.dart). Shows nothing, or
/// [fallback], for words without one.
class Picture extends StatelessWidget {
  const Picture(
    this.word, {
    super.key,
    this.size = 96,
    this.fallback,
    this.label,
  });
  final String word;
  final double size;
  final Widget? fallback;

  /// Said by screen readers. Leave it out when the picture is decoration.
  final String? label;

  static bool exists(String word) => pictureFor(word) != null;

  @override
  Widget build(BuildContext context) {
    final path = pictureFor(word);
    if (path == null) return fallback ?? const SizedBox.shrink();
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      // Keep the space, so the page doesn't jump when the picture arrives.
      frameBuilder:
          (_, child, frame, sync) => SizedBox(
            width: size,
            height: size,
            child: AnimatedOpacity(
              opacity: sync || frame != null ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: child,
            ),
          ),
      errorBuilder:
          (_, __, ___) => fallback ?? SizedBox(width: size, height: size),
    );
  }
}
